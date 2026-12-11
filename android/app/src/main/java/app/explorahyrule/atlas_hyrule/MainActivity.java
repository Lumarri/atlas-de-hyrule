package app.explorahyrule.atlas_hyrule;

import android.content.SharedPreferences;
import androidx.annotation.NonNull;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine engine) {
        super.configureFlutterEngine(engine);
        SharedPreferences prefs = getSharedPreferences("atlas", MODE_PRIVATE);
        new MethodChannel(engine.getDartExecutor().getBinaryMessenger(), "atlas/progreso")
            .setMethodCallHandler((call, result) -> {
                switch (call.method) {
                    case "load":
                        result.success(prefs.getString("v1", "{}"));
                        break;
                    case "save":
                        prefs.edit().putString("v1", (String) call.arguments).apply();
                        result.success(null);
                        break;
                    default:
                        result.notImplemented();
                }
            });
    }
}
