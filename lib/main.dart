import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_weather_app/models/weather_model.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<String> sehirler = [
    "İstanbul",
    "Kayseri",
    "Adana",
    "Hatay",
    "Gaziantep",
    "Denizli",
    "Antalya",
  ];
  Widget _buildWeatherCard(WeatherModel weatherModel) {
    return Card(
      margin: EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              weatherModel.name.toString(),
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            SizedBox(height: 8),
            Text(
              '${weatherModel.main!.temp!.round().toString()}°',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            SizedBox(height: 8),
            Text(weatherModel.weather![0].description.toString()),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Icon(Icons.water_drop),
                    SizedBox(height: 8),
                    Text(weatherModel.main!.humidity.toString()),
                  ],
                ),
                SizedBox(width: 32),
                Column(
                  children: [
                    Icon(Icons.air),
                    SizedBox(height: 8),
                    Text(weatherModel.wind!.speed.toString()),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text('Weather app')),
      body: Column(
        children: [
          if (weatherFuture != null)
            FutureBuilder(
              future: weatherFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                } else {
                  return _buildWeatherCard(snapshot.data!);
                }
              },
            ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemBuilder: (context, index) {
                final isSelected = secilenSehir == sehirler[index];
                return GestureDetector(
                  onTap: () => selectedCity(sehirler[index]),
                  child: Card(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                    child: Center(child: Text(sehirler[index])),
                  ),
                );
              },
              itemCount: sehirler.length,
            ),
          ),
        ],
      ),
    );
  }

  String? secilenSehir;
  Future<WeatherModel>? weatherFuture;

  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.openweathermap.org/data/2.5',
      queryParameters: {
        "appid": '64625b842055879bfdfb8d34ee8a43ce',
        "lang": 'tr',
        "units": 'metric',
      },
    ),
  );

  Future<WeatherModel> getWeather(String secilenSehir) async {
    final response = await dio.get(
      '/weather',
      queryParameters: {"q": secilenSehir},
    );
    var model = WeatherModel.fromJson(response.data);
    return model;
  }

  void selectedCity(String sehir) {
    setState(() {
      secilenSehir = sehir;
      getWeather(sehir);
      weatherFuture = getWeather(sehir);
    });
  }
}
