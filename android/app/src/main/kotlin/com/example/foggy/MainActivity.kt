package com.example.foggy

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.pm.PackageManager
import android.content.Intent
import android.net.Uri
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.os.Bundle
import android.view.WindowManager
import android.webkit.MimeTypeMap
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.io.FileInputStream
import java.io.FileOutputStream

   
                                        
                                                                          
                                  
   
class MainActivity : FlutterActivity() {
    private val pickRequestCode = 7431
    private val createDocRequestCode = 7432
    private val storagePermRequestCode = 7433
    private var pendingPick: MethodChannel.Result? = null

                                                                                
                                                                                 
                                                                          
    private var pickKind: String? = null
    private var pickTarget: String? = null
    private var copyingLost = false

    private class LostWaiter(val target: String, val result: MethodChannel.Result)

    companion object {
        private const val STATE_KIND = "foggy_pick_kind"
        private const val STATE_TARGET = "foggy_pick_target"
                                                                                 
        private var recovering = false
        private var lostPick: Map<String, Any?>? = null
        private var lostTarget: String? = null
        private val lostWaiters = ArrayList<LostWaiter>()
    }

    private class PendingSave(val src: File, val name: String, val result: MethodChannel.Result)
    private var pendingPermSave: PendingSave? = null                                                 
    private var pendingDocSave: PendingSave? = null                                       

    override fun onCreate(savedInstanceState: Bundle?) {
                                                                               
                                                                              
        window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE
        )
        super.onCreate(savedInstanceState)
        val k = savedInstanceState?.getString(STATE_KIND)
        if (k != null) {
                                                                               
            pickKind = k
            pickTarget = savedInstanceState?.getString(STATE_TARGET)
            recovering = true
        }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        pickKind?.let {
            outState.putString(STATE_KIND, it)
            outState.putString(STATE_TARGET, pickTarget)
        }
    }

    override fun onResume() {
        super.onResume()
                                                                               
                                                            
        if (recovering && !copyingLost) settleLost(null)
    }

                                                                             

    private fun consumeLost(target: String): Map<String, Any?>? {
        val r = lostPick
        if (r != null && lostTarget == target) {
            lostPick = null
            return r
        }
        return null
    }

    private fun settleLost(info: Map<String, Any?>?) {
        recovering = false
        copyingLost = false
        lostPick = info
        lostTarget = (info?.get("target") as? String)
        val waiters = ArrayList(lostWaiters)
        lostWaiters.clear()
        for (w in waiters) w.result.success(consumeLost(w.target))
    }

                                                                                             
    private fun handleTakeLostPick(target: String?, result: MethodChannel.Result) {
        val t = target ?: ""
        if (recovering) {
            lostWaiters.add(LostWaiter(t, result))
            return
        }
        result.success(consumeLost(t))
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "foggy/media")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "save" -> handleSave(call.argument("path"), call.argument("name"), result)
                    "pick" -> handlePick(call.argument("type"), call.argument("target"), result)
                    "takeLostPick" -> handleTakeLostPick(call.argument("target"), result)
                    "openUrl" -> handleOpenUrl(call.argument("url"), result)
                    "freeSpace" -> {
                        val p: String? = call.argument("path")
                        result.success(if (p == null) null else File(p).usableSpace)
                    }
                    else -> result.notImplemented()
                }
            }
    }

                                                                             

                                                                                        
    private fun handleOpenUrl(url: String?, result: MethodChannel.Result) {
        if (url == null || !url.startsWith("https://t.me/")) {
            result.error("BAD_URL", "This link is not allowed", null)
            return
        }
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
            result.success(true)
        } catch (e: Exception) {
            result.success(false)
        }
    }

                                                                        

    private fun handleSave(path: String?, name: String?, result: MethodChannel.Result) {
        if (path == null || name == null) {
            result.error("BAD_ARGS", "path/name missing", null)
            return
        }
        val src = File(path)
        if (!src.exists()) {
            result.error("NO_SOURCE", "The file to save was not found", null)
            return
        }
                                                                      
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
            checkSelfPermission(android.Manifest.permission.WRITE_EXTERNAL_STORAGE)
            != PackageManager.PERMISSION_GRANTED
        ) {
            if (pendingPermSave != null) {
                result.error("BUSY", "Another save is in progress", null)
                return
            }
            pendingPermSave = PendingSave(src, name, result)
            requestPermissions(
                arrayOf(android.Manifest.permission.WRITE_EXTERNAL_STORAGE),
                storagePermRequestCode
            )
            return
        }
        runSave(src, name, result)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int, permissions: Array<out String>, grantResults: IntArray
    ) {
        if (requestCode != storagePermRequestCode) {
            super.onRequestPermissionsResult(requestCode, permissions, grantResults)
            return
        }
        val p = pendingPermSave ?: return
        pendingPermSave = null
                                                                                     
        runSave(p.src, p.name, p.result)
    }

                                                                                          
    private fun runSave(src: File, name: String, result: MethodChannel.Result) {
        val main = Handler(Looper.getMainLooper())
        Thread {
            try {
                val where = save(src, name)
                main.post { result.success(where) }
            } catch (e: Exception) {
                main.post { saveWithPicker(src, name, result, e) }
            }
        }.start()
    }

                                                                                       
    private fun saveWithPicker(src: File, name: String, result: MethodChannel.Result, cause: Exception) {
        if (pendingDocSave != null) {
            result.error("SAVE_FAILED", cause.message ?: "Save failed", null)
            return
        }
        val ext = name.substringAfterLast('.', "").lowercase()
        val mime = MimeTypeMap.getSingleton().getMimeTypeFromExtension(ext)
            ?: "application/octet-stream"
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = mime
            putExtra(Intent.EXTRA_TITLE, name)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                putExtra(
                    DocumentsContract.EXTRA_INITIAL_URI,
                    DocumentsContract.buildDocumentUri(
                        "com.android.providers.downloads.documents", "downloads"
                    )
                )
            }
        }
        pendingDocSave = PendingSave(src, name, result)
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, createDocRequestCode)
        } catch (e: Exception) {
            pendingDocSave = null
            result.error("SAVE_FAILED", cause.message ?: e.message ?: "Save failed", null)
        }
    }

                                                                        
                                                                  
                                                                  
                                                                            

    @Suppress("DEPRECATION")
    private fun handlePick(kind: String?, target: String?, result: MethodChannel.Result) {
        if (pendingPick != null) {
            result.error("BUSY", "Another picker is already open", null)
            return
        }

                                                                   
        val candidates: List<Intent> = when (kind) {
            "image", "video" -> {
                val isImage = kind == "image"
                val mime = if (isImage) "image/*" else "video/*"
                val uriBase = if (isImage) MediaStore.Images.Media.EXTERNAL_CONTENT_URI
                              else MediaStore.Video.Media.EXTERNAL_CONTENT_URI
                val list = ArrayList<Intent>()
                                                                              
                                                                              
                                                             
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    list.add(Intent(MediaStore.ACTION_PICK_IMAGES).apply { this.type = mime })
                }
                list.add(Intent(Intent.ACTION_PICK).apply { setDataAndType(uriBase, mime) })
                list.add(Intent(Intent.ACTION_GET_CONTENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    this.type = mime
                })
                list
            }
            else -> listOf(
                Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    this.type = "*/*"
                                                                                  
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        putExtra(
                            DocumentsContract.EXTRA_INITIAL_URI,
                            DocumentsContract.buildDocumentUri(
                                "com.android.providers.downloads.documents", "downloads"
                            )
                        )
                    }
                },
                Intent(Intent.ACTION_GET_CONTENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    this.type = "*/*"
                }
            )
        }
        candidates.forEach { it.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION) }

        pendingPick = result
        pickKind = kind ?: "file"
        pickTarget = target ?: ""
        var lastError: Exception? = null
        for (intent in candidates) {
            try {
                startActivityForResult(intent, pickRequestCode)
                return
            } catch (e: ActivityNotFoundException) {
                lastError = e
            } catch (e: Exception) {
                lastError = e
                break
            }
        }
        pendingPick = null
        pickKind = null
        pickTarget = null
        result.error("PICK_FAILED", lastError?.message ?: "No picker available", null)
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == createDocRequestCode) {
            handleCreateDocResult(resultCode, data)
            return
        }
        if (requestCode != pickRequestCode) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pendingPick
        pendingPick = null
        val kind = pickKind
        val target = pickTarget
        pickKind = null
        pickTarget = null
        val uri: Uri? = data?.data
            ?: data?.clipData?.takeIf { it.itemCount > 0 }?.getItemAt(0)?.uri
        val main = Handler(Looper.getMainLooper())

        if (result == null) {
                                                                                  
                                                                                 
                                                               
            if (kind == null) return
            if (resultCode != Activity.RESULT_OK || uri == null) {
                settleLost(null)
                return
            }
            copyingLost = true
            Thread {
                val info: Map<String, Any?> = try {
                    val m = copyToCache(uri).toMutableMap()
                    m["kind"] = kind
                    m["target"] = target
                    m
                } catch (e: Throwable) {
                    mapOf("error" to (e.message ?: e.javaClass.simpleName), "target" to target)
                }
                main.post { settleLost(info) }
            }.start()
            return
        }

        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)                  
            return
        }
        Thread {
            try {
                val info = copyToCache(uri)
                main.post { result.success(info) }
            } catch (e: Throwable) {
                main.post { result.error("PICK_FAILED", e.message ?: e.javaClass.simpleName, null) }
            }
        }.start()
    }

    private fun handleCreateDocResult(resultCode: Int, data: Intent?) {
        val p = pendingDocSave ?: return
        pendingDocSave = null
        val uri: Uri? = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            p.result.success("cancelled")
            return
        }
        val main = Handler(Looper.getMainLooper())
        Thread {
            try {
                val written = contentResolver.openOutputStream(uri, "w")!!.use { out ->
                    FileInputStream(p.src).use { it.copyTo(out, 256 * 1024) }
                }
                if (written != p.src.length()) throw IOException("Incomplete write")
                main.post { p.result.success("picker") }
            } catch (e: Exception) {
                main.post { p.result.error("SAVE_FAILED", e.message, null) }
            }
        }.start()
    }

                                                                                 
    private fun copyToCache(uri: Uri): Map<String, Any?> {
        var name: String? = null
        try {
            contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
                ?.use { c -> if (c.moveToFirst()) name = c.getString(0) }
        } catch (e: Exception) {}
        val fileName = (name ?: uri.lastPathSegment ?: "file").substringAfterLast('/')
            .replace(Regex("[/:*?<>|]"), "_").replace("\"", "_").replace("\\", "_")
        var expected = -1L
        try {
            contentResolver.query(uri, arrayOf(OpenableColumns.SIZE), null, null, null)
                ?.use { c -> if (c.moveToFirst() && !c.isNull(0)) expected = c.getLong(0) }
        } catch (e: Exception) {}
        val dir = File(cacheDir, "picked").apply { mkdirs() }
                                                                         
        if (expected > 0 && dir.usableSpace < expected + 50L * 1024 * 1024) {
            val needMb = (expected + 50L * 1024 * 1024) / (1024 * 1024)
            val freeMb = dir.usableSpace / (1024 * 1024)
            throw IOException("Not enough free storage: need about $needMb MB, only $freeMb MB free")
        }
        val dest = File(dir, "${System.currentTimeMillis()}_$fileName")
        try {
            val input = contentResolver.openInputStream(uri)
                ?: throw IOException("Could not read the selected file")
            input.use { ins ->
                FileOutputStream(dest).use { out -> ins.copyTo(out, 256 * 1024) }
            }
                                                                                 
            if (expected > 0 && dest.length() < expected) {
                throw IOException("The file was copied incompletely")
            }
        } catch (e: Throwable) {
            try { dest.delete() } catch (ignored: Exception) {}
            throw e
        }
        val mime = contentResolver.getType(uri)
        return mapOf(
            "path" to dest.absolutePath,
            "name" to fileName,
            "size" to dest.length(),
            "mime" to mime
        )
    }

    private fun save(src: File, name: String): String {
        val ext = name.substringAfterLast('.', "").lowercase()
        val mime = MimeTypeMap.getSingleton().getMimeTypeFromExtension(ext)
            ?: "application/octet-stream"
        val isImage = mime.startsWith("image/")
        val isVideo = mime.startsWith("video/")
        val label = if (isImage || isVideo) "gallery" else "downloads"

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val collection = when {
                isImage -> MediaStore.Images.Media.EXTERNAL_CONTENT_URI
                isVideo -> MediaStore.Video.Media.EXTERNAL_CONTENT_URI
                else -> MediaStore.Downloads.EXTERNAL_CONTENT_URI
            }
            val relative = when {
                isImage -> Environment.DIRECTORY_PICTURES + "/Foggy"
                isVideo -> Environment.DIRECTORY_MOVIES + "/Foggy"
                else -> Environment.DIRECTORY_DOWNLOADS
            }
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, name)
                put(MediaStore.MediaColumns.MIME_TYPE, mime)
                put(MediaStore.MediaColumns.RELATIVE_PATH, relative)
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
            val resolver = contentResolver
            val uri = resolver.insert(collection, values)
                ?: throw IllegalStateException("Could not create file")
            try {
                val written = resolver.openOutputStream(uri)!!.use { out ->
                    FileInputStream(src).use { it.copyTo(out, 256 * 1024) }
                }
                if (written != src.length()) throw IOException("Incomplete write")
                values.clear()
                values.put(MediaStore.MediaColumns.IS_PENDING, 0)
                resolver.update(uri, values, null, null)
            } catch (e: Exception) {
                resolver.delete(uri, null, null)
                throw e
            }
        } else {
                                                                                     
            val dirType = when {
                isImage -> Environment.DIRECTORY_PICTURES
                isVideo -> Environment.DIRECTORY_MOVIES
                else -> Environment.DIRECTORY_DOWNLOADS
            }
            var dir = Environment.getExternalStoragePublicDirectory(dirType)
            if (isImage || isVideo) dir = File(dir, "Foggy")
            dir.mkdirs()
            var dest = File(dir, name)
            var i = 1
            while (dest.exists()) {
                val base = name.substringBeforeLast('.', name)
                val e = if (name.contains('.')) "." + name.substringAfterLast('.') else ""
                dest = File(dir, "$base ($i)$e")
                i++
            }
            src.copyTo(dest)
            if (!dest.exists() || dest.length() != src.length()) {
                throw IOException("Could not write to ${dest.absolutePath}")
            }
            MediaScannerConnection.scanFile(this, arrayOf(dest.absolutePath), arrayOf(mime), null)
        }
        return label
    }
}
