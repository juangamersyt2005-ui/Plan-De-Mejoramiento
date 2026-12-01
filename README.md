# Aplicación del Taller de Motocicletas

Aplicación Flutter para administrar clientes, motocicletas, órdenes, servicios y repuestos.

## Conexión a la API

La aplicación usa por defecto la API publicada en Render:

- API: <https://api-taller-motos-flask.onrender.com>
- Swagger: <https://api-taller-motos-flask.onrender.com/docs/>
- Prueba de conexión: <https://api-taller-motos-flask.onrender.com/api/salud>

La base de datos está en Aiven. Para usar la aplicación desde otro computador o celular solo se necesita conexión a Internet; no hay que instalar MySQL ni iniciar una API local.

Render puede tardar cerca de 50 segundos en responder a la primera solicitud después de un periodo sin uso.

## Ejecutar desde VS Code o Android Studio

1. Instala Flutter y Android Studio en el equipo.
2. Abre esta carpeta en VS Code o Android Studio.
3. En la terminal, ejecuta `flutter pub get`.
4. Conecta un celular Android con depuración USB o inicia un emulador.
5. Ejecuta `flutter run`.

## Crear una APK para instalar

En la terminal de esta carpeta, ejecuta:

```bash
flutter build apk --release
```

La APK se genera en `build/app/outputs/flutter-apk/app-release.apk`. Puedes copiarla a otros celulares Android; cada celular usará la API de Render y la base de datos de Aiven por Internet.
