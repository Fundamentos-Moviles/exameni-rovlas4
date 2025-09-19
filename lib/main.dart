import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(MemoramaApp());
}

class MemoramaApp extends StatelessWidget {
  const MemoramaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memorama',
      home: Memorama(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class Memorama extends StatefulWidget {
  const Memorama({super.key});

  @override
  _MemoramaState createState() => _MemoramaState();
}

class _MemoramaState extends State<Memorama> {
  // Tamaño de la cuadrícula
  int renglones = 5;
  int columnas = 4;
  
  List<Color> colores = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.yellow,
    Colors.pink,
    Colors.teal,
    Colors.indigo,
    Colors.brown,
  ];
  
  // Estados
  List<Color> cartas = [];
  List<bool> cartasVolteadas = [];
  List<bool> cartasPares = [];
  List<int> cartasSeleccionadas = [];
  bool winCondition = false;
  bool comparando = false;
  
  @override
  void initState() {
    super.initState();
    inicializarJuego();
  }
  
  void inicializarJuego() {
    // Crear lista de cartas
    cartas = [];
    for (int i = 0; i < (renglones * columnas) / 2; i++) {
      cartas.add(colores[i]);
      cartas.add(colores[i]);
    }
    
    cartas.shuffle(Random());
    
    // Inicializar estados
    cartasVolteadas = List.filled(renglones * columnas, false);
    cartasPares = List.filled(renglones * columnas, false);
    cartasSeleccionadas = [];
    winCondition = false;
    comparando = false;
    
    setState(() {});
  }
  
  void voltearCarta(int index) {
    if (comparando || cartasVolteadas[index] || cartasPares[index]) {
      return;
    }
    
    setState(() {
      cartasVolteadas[index] = true;
      cartasSeleccionadas.add(index);
    });
    
    if (cartasSeleccionadas.length == 2) {
      comparando = true;
      Future.delayed(Duration(milliseconds: 1000), () {
        compararCartas();
      });
    }
  }
  
  void compararCartas() {
    int carta1 = cartasSeleccionadas[0];
    int carta2 = cartasSeleccionadas[1];
    
    setState(() {
      if (cartas[carta1] == cartas[carta2]) {
        // coinciden
        cartasPares[carta1] = true;
        cartasPares[carta2] = true;
      } else {
        // no coinciden
        cartasVolteadas[carta1] = false;
        cartasVolteadas[carta2] = false;
      }
      
      cartasSeleccionadas.clear();
      comparando = false;
      
      // Verificar si el juego terminó
      for (bool emparejada in cartasPares) {
        if (!emparejada) {
          return;
        }
      }
      winCondition = true;
    });
  }
  
  void reiniciarJuego() {
    inicializarJuego();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Memorama'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: reiniciarJuego,
            tooltip: 'Reiniciar Juego',
          ),
        ],
      ),
      
      body: Column(
        children: [
          // Nombre
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black,
            ),

            child: Text(
              'Salvador Javier Pérez Ramírez',
              style: TextStyle(
                fontSize: 20,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          
          // Cuadrícula
          Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: AspectRatio(
                  aspectRatio: columnas / renglones,
                  child: GridView.builder(
                    physics: NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columnas,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: renglones * columnas,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => voltearCarta(index),
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                            color: cartasVolteadas[index] || cartasPares[index] ? cartas[index] : Colors.grey[400],
                          ),
                          child: cartasPares[index]
                              ? Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 30,
                                )
                              : Container(),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          
          // Mensaje de juego terminado
          if (winCondition)
            Container(
              margin: EdgeInsets.all(16),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green, width: 2),
              ),
              child: Column(
                children: [
                  Text(
                    '¡Ganaste!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 25, 114, 29),
                    ),
                  ),
                  Text(
                    'Eres el memo del rama',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.green[700],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}