import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  // Avvia l'applicazione Flutter
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // MaterialApp contiene tutta la struttura principale dell'app
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StopWatchPage(),
    );
  }
}

class StopWatchPage extends StatefulWidget {
  @override
  State<StopWatchPage> createState() => _StopWatchPageState();
}

class _StopWatchPageState extends State<StopWatchPage> {
  // Stream 1: emette i millisecondi aggiornati ogni 100 ms
  StreamController<int> tickStream = StreamController<int>.broadcast();

  // Stream 2: riceve i millisecondi e calcola i secondi trascorsi
  StreamController<int> secondsStream = StreamController<int>.broadcast();

  // Permette di ascoltare tickStream
  StreamSubscription<int>? tickSubscription;

  // Timer che scatta ogni 100 millisecondi
  Timer? timer;

  // Millisecondi totali del cronometro
  int millisecondi = 0;

  // Testo del pulsante principale (START / STOP / RESET)
  String statoPulsante = 'START';

  // Indica se il cronometro è fermo (per abilitare RESUME)
  bool fermato = false;

  @override
  void initState() {
    super.initState();

    // Lo stream dei secondi ascolta i valori emessi da tickStream.
    // Ogni volta che i millisecondi raggiungono un multiplo di 1000,
    // significa che è passato un intero secondo.
    tickSubscription = tickStream.stream.listen((ms) {
      if (ms % 1000 == 0) {
        secondsStream.add(ms ~/ 1000);
      }
    });
  }

  // Gestisce il comportamento del pulsante START / STOP / RESET
  void cambiStato() {
    // Se clicco START, avvio il cronometro
    if (statoPulsante == 'START') {
      statoPulsante = 'STOP';
      fermato = false;

      // Timer che aggiorna i millisecondi ogni 100 ms
      timer = Timer.periodic(Duration(milliseconds: 100), (_) {
        millisecondi += 100;
        tickStream.add(millisecondi); // aggiorna lo stream
      });

    // Se clicco STOP, fermo il timer
    } else if (statoPulsante == 'STOP') {
      timer?.cancel();
      statoPulsante = 'RESET';
      fermato = true; // abilita il pulsante RESUME

    // Se clicco RESET, riporto il timer a zero
    } else if (statoPulsante == 'RESET') {
      millisecondi = 0;
      statoPulsante = 'START';
      fermato = false;

      tickStream.add(0);       // reset dello stream principale
      secondsStream.add(0);    // reset dello stream dei secondi
    }

    setState(() {});
  }

  // Funzione che permette di riprendere il conteggio dopo STOP
  void riprendi() {
    if (fermato) {
      statoPulsante = 'STOP';
      fermato = false;

      timer = Timer.periodic(Duration(milliseconds: 100), (_) {
        millisecondi += 100;
        tickStream.add(millisecondi);
      });

      setState(() {});
    }
  }

  // Converte i millisecondi in formato HH:MM:SS
  String formattaTempo(int ms) {
    int ore = ms ~/ 3600000;
    int minuti = (ms % 3600000) ~/ 60000;
    int secondi = (ms % 60000) ~/ 1000;

    return '${ore.toString().padLeft(2, '0')}:'
           '${minuti.toString().padLeft(2, '0')}:'
           '${secondi.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    // Libera tutte le risorse quando la pagina viene chiusa
    timer?.cancel();
    tickSubscription?.cancel();
    tickStream.close();
    secondsStream.close();
    super.dispose();
  }

  // Costruisce la parte grafica dell'app
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 40),

            // Titolo della schermata
            Text(
              '40ª ESTRA FIRENZE MARATHON',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                color: Color(0xFFFF1493),
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 20),

            // Linea orizzontale decorativa
            Container(
              width: double.infinity,
              height: 1,
              color: Colors.grey,
              margin: EdgeInsets.symmetric(horizontal: 40),
            ),

            SizedBox(height: 60),

            Text(
              'RACE TIME',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                color: Color(0xFF87CEEB),
                letterSpacing: 2,
              ),
            ),

            SizedBox(height: 30),

            // Mostra il tempo tramite lo stream principale
            StreamBuilder<int>(
              stream: tickStream.stream,
              initialData: 0,
              builder: (context, snapshot) {
                return Text(
                  formattaTempo(snapshot.data!),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 80,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),

            SizedBox(height: 50),

            // Semplice etichetta come richiesto
            Text(
              'ELAPSED TIME',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                color: Color(0xFFFFB6C1),
                letterSpacing: 2,
              ),
            ),

            SizedBox(height: 20),

            Spacer(),

            // Pulsanti in basso
            Padding(
              padding: EdgeInsets.only(bottom: 40, right: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Pulsante principale START / STOP / RESET
                  ElevatedButton(
                    onPressed: cambiStato,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[800],
                      padding: EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 20,
                      ),
                    ),
                    child: Text(
                      statoPulsante,
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  SizedBox(width: 20),

                  // Pulsante RESUME (attivato solo dopo STOP)
                  ElevatedButton(
                    onPressed: fermato ? riprendi : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[800],
                      disabledBackgroundColor: Colors.grey[900],
                      padding: EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 20,
                      ),
                    ),
                    child: Text(
                      'RESUME',
                      style: TextStyle(
                        fontSize: 18,
                        color: fermato ? Colors.white : Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
