# EvoData Stop Watch

**Di:** Mattia Girometti
**Classe:** 5 IB

## Descrizione

Applicazione Flutter che simula un cronometro digitale utilizzando due stream indipendenti:

- Il **primo stream** genera i millisecondi aggiornandosi ogni 100 ms.
- Il **secondo stream** ascolta il primo e calcola i secondi trascorsi.

L’interfaccia visualizza il tempo in formato **HH:MM:SS** e fornisce i comandi **START**, **STOP**, **RESUME** e **RESET**.

## Funzionamento Generale

1. L’utente preme **START** per avviare il cronometro.
2. Un `Timer.periodic` incrementa i millisecondi e li invia al primo stream (`tickStream`).
3. Il secondo stream (`secondsStream`) riceve i millisecondi e aggiorna i secondi ogni volta che si raggiunge un multiplo di 1000 ms.
4. Uno `StreamBuilder` ricostruisce automaticamente il testo che mostra il tempo formattato.
5. Con **STOP** il cronometro viene messo in pausa.
6. Con **RESUME** il conteggio riprende dal punto in cui si era fermato.
7. Con **RESET** il cronometro torna a zero e gli stream vengono resettati.

## Scelte di Sviluppo

### Utilizzo dei due StreamController

Per rispettare la consegna sono stati creati due stream distinti:

- `tickStream`: gestisce i millisecondi aggiornati dal timer ogni 100 ms.
- `secondsStream`: ascolta `tickStream` e calcola il numero di secondi trascorsi.

Anche se a schermo viene mostrato solo il tempo completo in HH:MM:SS, entrambi gli stream sono implementati e utilizzati nella logica dell’applicazione.

### Timer.periodic

È stato utilizzato `Timer.periodic()` per avere un controllo semplice e diretto sugli intervalli di aggiornamento (100 ms) senza introdurre concetti più complessi come async/await o librerie esterne.

### Formattazione del Tempo

I millisecondi vengono trasformati in:

- ore
- minuti
- secondi

tramite divisioni intere e operazioni di modulo, e infine convertiti in una stringa nel formato `"HH:MM:SS"` con `padLeft(2, '0')` per mantenere sempre due cifre.

### Gestione del Pulsante Principale

Il pulsante principale cambia comportamento in base allo stato:

- **START** → avvia il timer e inizia a incrementare i millisecondi
- **STOP** → ferma il timer e abilita il pulsante **RESUME**
- **RESET** → azzera il tempo e riporta lo stato iniziale

La variabile booleana `fermato` serve per sapere se il cronometro è in pausa e per controllare se il pulsante **RESUME** deve essere attivo o disabilitato.

### StreamBuilder

La visualizzazione del tempo avviene tramite uno `StreamBuilder<int>` collegato a `tickStream`.  
Ogni volta che lo stream emette un nuovo valore di millisecondi, lo `StreamBuilder` aggiorna automaticamente il widget `Text` che mostra il tempo formattato.

### Pulizia delle Risorse

Nel metodo `dispose()` vengono chiusi:

- il `Timer`
- la `StreamSubscription` che ascolta `tickStream`
- entrambi gli `StreamController` (`tickStream` e `secondsStream`)

Questo evita memory leak e comportamenti imprevisti quando la pagina viene chiusa.

## Funzioni Principali del Codice

### `initState()`
Collega il secondo stream (`secondsStream`) al primo (`tickStream`).  
Ogni volta che il valore dei millisecondi è multiplo di 1000, calcola i secondi trascorsi e li emette sullo stream dei secondi.

---

### `cambiStato()`
Gestisce la logica del pulsante principale:

- **START** → crea il `Timer.periodic` che incrementa i millisecondi.  
- **STOP** → ferma il timer e imposta lo stato successivo su `RESET`.  
- **RESET** → azzera il conteggio e invia `0` a entrambi gli stream.

---

### `riprendi()`
Viene chiamata quando l’utente preme **RESUME**.  
Riavvia il `Timer.periodic` solo se il cronometro era stato fermato con **STOP**, senza perdere il tempo già accumulato.

---

### `formattaTempo(int ms)`
Riceve i millisecondi totali e li converte in ore, minuti e secondi.  
Restituisce una stringa nel formato `"HH:MM:SS"` pronta per essere visualizzata nell’interfaccia.

---

### `dispose()`
- Ferma il timer.  
- Annulla la subscription allo stream dei millisecondi.  
- Chiude entrambi gli stream (`tickStream` e `secondsStream`) per liberare risorse.

---

### `build(BuildContext context)`
Costruisce l’interfaccia grafica dell’applicazione:

- titolo della maratona  
- testo **“RACE TIME”**  
- display centrale con il tempo formattato (`HH:MM:SS`) collegato allo stream  
- scritta **“ELAPSED TIME”**  
- pulsanti **START / STOP / RESET** e **RESUME**, allineati in basso a destra  
