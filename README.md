# 4 Retos Flutter con APIs (`retos_apis_flutter`)

Aplicación Flutter que reúne en una sola interfaz (con `NavigationBar` de Material 3) los **4 retos prácticos de consumo de APIs**:

1. **🚀 Reto 1 · Recomendador de Películas del Fin de Semana**: selección por estado de ánimo, botón de recomendación al azar y tarjetas con póster y calificación. Soporta **TMDB** (`--dart-define=TMDB_API_KEY=...`), **OMDb** y funciona de inmediato sin API key con la API pública de iTunes Search.
2. **🐱 Reto 2 · Generador de Memes de Gatos con Filtros**: consume **Cataas (Cats as a Service)** construyendo dinámicamente la URL con la frase escrita en un `TextField` y filtros visuales (`Normal`, `Blanco y negro`, `Negativo`).
3. **☀️ Reto 3 · App del Clima Minimalista**: búsqueda por ciudad y botón de geolocalización con `geolocator`, estados de carga con `CircularProgressIndicator` y soporte para **OpenWeatherMap** (`--dart-define=OPENWEATHER_API_KEY=...`) o **Open-Meteo** sin necesidad de clave.
4. **₿ Reto 4 · Convertidor de Criptomonedas en Tiempo Real**: consume la API pública sin autenticación de **CoinGecko** para **Bitcoin (BTC)**, **Ethereum (ETH)** y **Solana (SOL)**, calculando dinámicamente cuántas fracciones se compran con el monto en USD ingresado.

## Cómo ejecutar

```powershell
cd retos_apis_flutter
flutter pub get
flutter test
flutter analyze
flutter run
```
