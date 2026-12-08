package com.x1aom1watchs4.hrumzer.companion

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Bluetooth
import androidx.compose.material.icons.rounded.Language
import androidx.compose.material.icons.rounded.Search
import androidx.compose.material.icons.rounded.Watch
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp

class MainActivity : ComponentActivity() {
    private lateinit var bridge: WearableBridge

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        bridge = WearableBridge(this)
        setContent {
            WristWebTheme {
                CompanionScreen(
                    onConnect = { bridge.connect(it) },
                    onOpenUrl = { bridge.openUrl(it) }
                )
            }
        }
    }

    override fun onDestroy() {
        if (::bridge.isInitialized) bridge.close()
        super.onDestroy()
    }
}

@Composable
private fun WristWebTheme(content: @Composable () -> Unit) {
    val context = androidx.compose.ui.platform.LocalContext.current
    val scheme = if (android.os.Build.VERSION.SDK_INT >= 31) dynamicLightColorScheme(context) else lightColorScheme()
    MaterialTheme(colorScheme = scheme, content = content)
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun CompanionScreen(
    onConnect: ((String) -> Unit) -> Unit,
    onOpenUrl: (String) -> Unit
) {
    var address by remember { mutableStateOf("") }
    var note by remember { mutableStateOf("Запускаем Xiaomi XMS…") }

    LaunchedEffect(Unit) { onConnect { note = it } }

    Scaffold(topBar = {
        CenterAlignedTopAppBar(title = {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                Text("Wrist Web", fontWeight = FontWeight.SemiBold)
                Text("XIAOMI XMS COMPANION", style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        })
    }) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding)
                .verticalScroll(rememberScrollState()).padding(20.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            Surface(
                shape = RoundedCornerShape(28.dp),
                color = MaterialTheme.colorScheme.primaryContainer,
                modifier = Modifier.fillMaxWidth()
            ) {
                Column(Modifier.padding(22.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Icon(Icons.Rounded.Watch, contentDescription = null,
                        tint = MaterialTheme.colorScheme.onPrimaryContainer)
                    Text("Браузер на запястье", style = MaterialTheme.typography.headlineSmall,
                        fontWeight = FontWeight.Bold, color = MaterialTheme.colorScheme.onPrimaryContainer)
                    Text("Телефон загружает страницы и передаёт текст и ссылки на Xiaomi Watch S4.",
                        color = MaterialTheme.colorScheme.onPrimaryContainer)
                }
            }

            Text("Состояние", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.SemiBold)
            Card(shape = RoundedCornerShape(24.dp)) {
                Column(Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(Icons.Rounded.Bluetooth, contentDescription = null)
                        Spacer(Modifier.width(12.dp))
                        Column(Modifier.weight(1f)) {
                            Text("Связь с часами", fontWeight = FontWeight.Medium)
                            Text(note, style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                    }
                    Button(onClick = { onConnect { note = it } }, modifier = Modifier.fillMaxWidth()) {
                        Text("Проверить подключение")
                    }
                    HorizontalDivider()
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(Icons.Rounded.Language, contentDescription = null)
                        Spacer(Modifier.width(12.dp))
                        Column {
                            Text("Интернет телефона", fontWeight = FontWeight.Medium)
                            Text("Телефон должен быть включён и иметь доступ в интернет.",
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                    }
                }
            }

            Text("Быстрый адрес", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.SemiBold)
            OutlinedTextField(
                value = address, onValueChange = { address = it },
                modifier = Modifier.fillMaxWidth(), singleLine = true,
                label = { Text("https://example.com") },
                leadingIcon = { Icon(Icons.Rounded.Search, contentDescription = null) },
                shape = RoundedCornerShape(20.dp)
            )
            Button(
                onClick = {
                    val value = address.trim()
                    if (value.startsWith("https://") || value.startsWith("http://")) {
                        onOpenUrl(value)
                        note = "Команда отправлена часам"
                    } else note = "Введи полный адрес с http:// или https://"
                },
                modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(20.dp)
            ) { Text("Открыть на часах") }

            Card(shape = RoundedCornerShape(24.dp), colors = CardDefaults.cardColors(
                containerColor = MaterialTheme.colorScheme.surfaceContainerLow
            )) {
                Column(Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text("Как работает", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
                    Text("Часы отправляют запрос через interconnect. XMS принимает его на телефоне, загружает сайт и возвращает текст с найденными ссылками.",
                        style = MaterialTheme.typography.bodyMedium)
                }
            }
        }
    }
}
