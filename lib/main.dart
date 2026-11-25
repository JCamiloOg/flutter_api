import 'package:flutter/material.dart';
import 'package:flutter_api/shared/app_theme.dart';
import 'package:flutter_api/shared/main_shell.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Material App',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: Scaffold(body: MainShell()),
    );
  }
}

// REVISAR shared/app_theme.dart para ver los colores y aplicarlos adecuado
// EJEMPLO DE USO DE LOS COLORES
// context.colors son colores dependiendo del modo de celular  claro/oscuro
// IsabelColors. son colores estaticos
/* 
Container(
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: context.colors.appSurfaceAlt, // --app-surface-alt
    borderRadius: BorderRadius.circular(12),
    border: Border.all(
      color: context.colors.appBorder, // --app-border
    ),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Título Principal',
        style: TextStyle(
          color: context.colors.appText, // --app-text
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'Subtítulo secundario',
        style: TextStyle(
          color: context.colors.appMuted, // --app-muted
        ),
      ),
      const SizedBox(height: 12),
      // Uso de color estático de marca
      Container(
        height: 4,
        width: 40,
        color: IsabelColors.brandSky, // --color-brand-sky
      ),
    ],
  ),
)
*/
