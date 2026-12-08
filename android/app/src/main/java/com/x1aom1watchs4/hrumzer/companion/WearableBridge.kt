package com.x1aom1watchs4.hrumzer.companion

import android.content.Context
import android.net.Uri
import android.os.Handler
import android.os.Looper
import com.xiaomi.xms.wearable.Wearable
import com.xiaomi.xms.wearable.auth.Permission
import com.xiaomi.xms.wearable.message.MessageApi
import com.xiaomi.xms.wearable.message.OnMessageReceivedListener
import com.xiaomi.xms.wearable.node.Node
import org.json.JSONObject
import org.jsoup.Jsoup
import java.net.HttpURLConnection
import java.net.URL
import java.nio.charset.StandardCharsets
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Foreground XMS bridge. The companion must remain running while a page is fetched.
 * Requests use the same interconnect/XMS message channel as the WristBook sample.
 */
class WearableBridge(context: Context) {
    private val appContext = context.applicationContext
    private val main = Handler(Looper.getMainLooper())
    private val io = Executors.newSingleThreadExecutor()
    @Volatile private var connectedNode: Node? = null
    @Volatile private var statusCallback: ((String) -> Unit)? = null
    @Volatile private var listenerRegistered = false

    private val messageApi by lazy { Wearable.getMessageApi(appContext) }

    private val messageListener = OnMessageReceivedListener { _, message ->
        val raw = String(message, StandardCharsets.UTF_8)
        val sourceNodeId = connectedNode?.id ?: return@OnMessageReceivedListener
        io.execute { handleRequest(sourceNodeId, raw) }
    }

    fun connect(onStatus: (String) -> Unit) {
        statusCallback = onStatus
        postStatus("Ищем часы через Xiaomi XMS…")
        findNode { node ->
            authorizeAndOpen(node)
        }
    }

    fun reconnect() {
        val callback = statusCallback ?: return
        connect(callback)
    }

    fun openUrl(url: String) {
        val node = connectedNode
        if (node == null) {
            postStatus("Часы пока не подключены")
            return
        }
        val payload = JSONObject()
            .put("type", "open_url")
            .put("url", url)
            .toString()
        send(node.id, payload)
    }

    private fun findNode(onFound: (Node) -> Unit) {
        val completed = AtomicBoolean(false)
        val timeout = Runnable {
            if (completed.compareAndSet(false, true)) {
                postStatus("Часы не найдены. Проверь подключение в Mi Fitness.")
            }
        }
        main.postDelayed(timeout, 12_000)
        try {
            Wearable.getNodeApi(appContext).connectedNodes
                .addOnSuccessListener { nodes ->
                    if (!completed.compareAndSet(false, true)) return@addOnSuccessListener
                    main.removeCallbacks(timeout)
                    val node = nodes.firstOrNull()
                    if (node == null) {
                        connectedNode = null
                        postStatus("Нет подключённых часов")
                    } else {
                        connectedNode = node
                        postStatus("Найдены часы: " + node.name + ". Проверяю доступ…")
                        onFound(node)
                    }
                }
                .addOnFailureListener { error ->
                    if (!completed.compareAndSet(false, true)) return@addOnFailureListener
                    main.removeCallbacks(timeout)
                    postStatus("Ошибка поиска часов: " + (error.message ?: "неизвестно"))
                }
        } catch (error: Throwable) {
            if (completed.compareAndSet(false, true)) {
                main.removeCallbacks(timeout)
                postStatus("XMS: " + (error.message ?: "ошибка поиска"))
            }
        }
    }

    private fun authorizeAndOpen(node: Node) {
        try {
            Wearable.getAuthApi(appContext)
                .checkPermissions(node.id, arrayOf(Permission.DEVICE_MANAGER))
                .addOnSuccessListener { grants ->
                    if (grants.any { !it }) {
                        postStatus("Запрашиваю разрешение на связь с часами…")
                        Wearable.getAuthApi(appContext)
                            .requestPermission(node.id, Permission.DEVICE_MANAGER)
                            .addOnSuccessListener {
                                postStatus("Подтверди разрешение на телефоне/часах, если появится запрос.")
                                registerListenerAndLaunch(node)
                            }
                            .addOnFailureListener { error ->
                                postStatus("Нет разрешения XMS: " + (error.message ?: "ошибка"))
                            }
                    } else {
                        registerListenerAndLaunch(node)
                    }
                }
                .addOnFailureListener { error ->
                    postStatus("Не удалось проверить XMS-разрешение: " + (error.message ?: "ошибка"))
                }
        } catch (error: Throwable) {
            postStatus("Ошибка XMS: " + (error.message ?: "неизвестно"))
        }
    }

    private fun registerListenerAndLaunch(node: Node) {
        try {
            if (!listenerRegistered) {
                messageApi.addListener(node.id, messageListener)
                    .addOnSuccessListener { listenerRegistered = true }
                    .addOnFailureListener { error ->
                        postStatus("Не удалось включить приём сообщений XMS: " + (error.message ?: "ошибка"))
                    }
            }
            Wearable.getNodeApi(appContext)
                .launchWearApp(node.id, "/pages/index")
                .addOnSuccessListener {
                    postStatus("XMS подключён · " + node.name + ". Открой Wrist Web на часах.")
                }
                .addOnFailureListener { error ->
                    postStatus("Связь есть, но не удалось открыть Wrist Web: " + (error.message ?: "ошибка"))
                }
        } catch (error: Throwable) {
            postStatus("Ошибка запуска приложения на часах: " + (error.message ?: "ошибка"))
        }
    }

    private fun handleRequest(sourceNodeId: String, raw: String) {
        val request = try { JSONObject(raw) } catch (_: Throwable) { return }
        if (request.optString("type") != "request") return
        val id = request.optString("id")
        val address = request.optString("url")
        if (id.isBlank() || !(address.startsWith("https://") || address.startsWith("http://"))) {
            send(sourceNodeId, JSONObject().put("type", "response_start")
                .put("id", id).put("error", "Нужен корректный HTTP/HTTPS адрес").toString())
            return
        }
        postStatus("Загружаю страницу на телефоне…")
        try {
            val connection = URL(address).openConnection() as HttpURLConnection
            connection.connectTimeout = 12_000
            connection.readTimeout = 18_000
            connection.instanceFollowRedirects = true
            connection.setRequestProperty("User-Agent", "WristWeb/1.0 Android Companion")
            connection.setRequestProperty("Accept", "text/html,text/plain,*/*")
            val code = connection.responseCode
            val stream = if (code >= 400) connection.errorStream else connection.inputStream
            val html = stream?.bufferedReader(Charsets.UTF_8)?.use { it.readText() }.orEmpty()
            val finalUrl = connection.url.toString()
            connection.disconnect()
            if (code >= 400) throw IllegalStateException("HTTP " + code)
            val doc = Jsoup.parse(html, finalUrl)
            val title = doc.title().take(100)
            doc.select("script,style,noscript,svg,iframe,nav,footer,header").remove()
            val bodyText = (doc.body()?.text() ?: doc.text()).take(14000)
            val links = JSONArrayBuilder.from(doc, finalUrl)
            send(sourceNodeId, JSONObject().put("type", "response_start").put("id", id)
                .put("url", finalUrl).put("title", title).put("links", links).toString())
            val parts = bodyText.chunked(850)
            parts.forEachIndexed { index, part ->
                send(sourceNodeId, JSONObject().put("type", "response_chunk")
                    .put("id", id).put("index", index).put("text", part).toString())
            }
            send(sourceNodeId, JSONObject().put("type", "response_end")
                .put("id", id).put("totalChunks", parts.size).toString())
            postStatus("Страница передана на часы")
        } catch (error: Throwable) {
            send(sourceNodeId, JSONObject().put("type", "response_start").put("id", id)
                .put("error", error.message ?: "Не удалось загрузить страницу").toString())
            send(sourceNodeId, JSONObject().put("type", "response_end").put("id", id)
                .put("totalChunks", 0).toString())
            postStatus("Ошибка загрузки: " + (error.message ?: "неизвестно"))
        }
    }

    private fun send(nodeId: String, payload: String) {
        try {
            messageApi.sendMessage(nodeId, payload.toByteArray(StandardCharsets.UTF_8))
                .addOnFailureListener { error ->
                    postStatus("Ошибка отправки на часы: " + (error.message ?: "XMS"))
                }
        } catch (error: Throwable) {
            postStatus("Ошибка XMS-отправки: " + (error.message ?: "неизвестно"))
        }
    }

    private fun postStatus(value: String) {
        main.post { statusCallback?.invoke(value) }
    }

    fun close() {
        try {
            if (listenerRegistered) connectedNode?.let { messageApi.removeListener(it.id) }
        } catch (_: Throwable) { }
        listenerRegistered = false
        io.shutdownNow()
    }
}

private object JSONArrayBuilder {
    fun from(doc: org.jsoup.nodes.Document, base: String): org.json.JSONArray {
        val result = org.json.JSONArray()
        val seen = HashSet<String>()
        doc.select("a[href]").forEach { link ->
            if (result.length() >= 18) return@forEach
            val href = link.attr("href").trim()
            val redirect = if (href.startsWith("/url?") || href.contains("google.")) {
                val parsed = Uri.parse(href)
                parsed.getQueryParameter("q") ?: parsed.getQueryParameter("url")
            } else null
            val url = redirect ?: link.absUrl("href")
            val title = link.text().trim()
            val isWebUrl = url.startsWith("https://") || url.startsWith("http://")
            val isSearchInternal = Uri.parse(url).host?.contains("google.") == true
            if (isWebUrl && !isSearchInternal && title.length >= 2 && seen.add(url)) {
                val parentText = link.parent()?.text()?.trim().orEmpty()
                val snippet = parentText.removePrefix(title).trim().take(180)
                result.put(JSONObject()
                    .put("title", title.take(90))
                    .put("snippet", snippet)
                    .put("url", url.take(250)))
            }
        }
        return result
    }
}
