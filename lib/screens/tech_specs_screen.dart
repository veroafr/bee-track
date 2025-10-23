import 'package:flutter/material.dart';

class TechSpecsScreen extends StatelessWidget {
  const TechSpecsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ficha técnica')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text('Rangos esperados para colmena', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('• Temperatura interna ideal: 32–36 °C (crítico > 38 °C)'),
          Text('• Humedad ideal: 17–18 % (aceptable ≤ 20 %, crítico > 20 %)'),
          Text('• Actividad: OK ≥ 60; atención 40–59; crítico < 40 (referencia práctica)'),
          Text('• Peso: depende del modelo; caídas bruscas = alerta'),

          SizedBox(height: 16),
          Text('Estándares UE — calidad de miel (Directiva 2001/110/EC, resumen)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('• Contenido de agua: ≤ 20 % (≈23 % para brezos específicos)'),
          Text('• Fructosa + glucosa: > 60 g/100 g (miel de néctar); > 45 g/100 g (mielada)'),
          Text('• Sacarosa: ≤ 5 g/100 g'),
          Text('• Sustancias insolubles: ≤ 0,1 g/100 g (0,5 en pressed honey)'),
          Text('• Conductividad: < 0,8 mS/cm para néctar (mielada suele > 0,8)'),
          Text('• Diastasa: ≥ 8 Schade'),
          Text('• HMF: ≤ 40 mg/kg'),

          SizedBox(height: 16),
          Text('Nota: En Rivera/Livramento se recomienda cosechar con ≤18 % de humedad para evitar fermentación.'),
        ],
      ),
    );
  }
}
