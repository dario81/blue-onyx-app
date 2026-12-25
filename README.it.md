# Blue Onyx per Home Assistant

Un'app di Home Assistant che esegue [Blue Onyx](https://github.com/xnorpx/blue-onyx), un servizio
locale che riconosce oggetti nelle immagini, usando il processore. È pensata per
[Clip Detect](https://github.com/dario81/clip-detect) e funziona con qualsiasi programma capace
di inviare immagini a un indirizzo Blue Onyx o CodeProject.AI.

[Read in English](README.md)

<img src="docs/images/result.jpg" width="700" alt="Una persona trovata in un giardino e riquadrata da Clip Detect">

**Contenuto:** [Installazione](#installazione) · [Opzioni](#opzioni) · [Modelli](#modelli) · [Esempi](#esempi) · [Pagina web e sicurezza](#pagina-web-e-sicurezza) · [Problemi](#problemi) · [Limiti](#limiti)

## Due progetti che lavorano insieme

| Progetto | Che cos'è | Che cosa fa |
|---|---|---|
| [Clip Detect](https://github.com/dario81/clip-detect/blob/main/README.it.md) | Integrazione | Prende foto e filmati dalle telecamere, invia i fotogrammi da analizzare e dà alle automazioni il risultato, la foto con il riquadro e il filmato. |
| [Blue Onyx per Home Assistant](https://github.com/dario81/blue-onyx-app/blob/main/README.it.md) | App | Riceve ogni fotogramma e risponde con gli oggetti trovati e la loro posizione. |

`telecamera → Clip Detect → Blue Onyx → Clip Detect → la tua automazione`

Per usarli insieme, tutto dentro Home Assistant:

1. Installa e avvia l'[app Blue Onyx](https://github.com/dario81/blue-onyx-app/blob/main/README.it.md#installazione), poi copia l'indirizzo che trovi nel suo registro.
2. Installa [Clip Detect](https://github.com/dario81/clip-detect/blob/main/README.it.md#installazione) e inserisci quell'indirizzo.
3. Aggiungi le telecamere in Clip Detect e crea un'automazione da uno dei suoi blueprint.

Ognuno funziona anche da solo: Clip Detect accetta un server Blue Onyx su un altro computer, e
l'app accetta immagini da altri programmi.

## Installazione

Serve Home Assistant OS su un computer Intel o AMD a 64 bit, con circa 400 MB di memoria libera e
400 MB di spazio su disco.

1. Apri **Impostazioni → Applicazioni → Raccolta delle app**. Nel menu in alto a destra scegli
   **Archivi digitali**.

   <img src="docs/images/it/store.png" width="700" alt="Il menu della raccolta delle app">

2. Premi **Aggiungi** e inserisci `https://github.com/dario81/blue-onyx-app`.

   <img src="docs/images/it/repository.png" width="430" alt="Finestra con l'indirizzo dell'archivio">

3. Torna alla raccolta, apri **Blue Onyx** e installala. Home Assistant costruisce l'app sul tuo
   computer dai file ufficiali di Blue Onyx, controllandone l'integrità: può volerci qualche minuto.
4. Avviala, poi attiva **Esegui dall'avvio** e **Sistema di controllo e sorveglianza**.

   <img src="docs/images/it/info.png" width="700" alt="La pagina dell'app">

5. Apri il **Registro**. Al primo avvio scarica il modello (da 80 a 140 MB). Quando leggi
   `Detector ready`, l'app funziona. Una delle prime righe mostra il suo **indirizzo**:

   <img src="docs/images/it/log.png" width="700" alt="Il registro con l'indirizzo dell'app">

6. Inserisci quell'indirizzo in
   [Clip Detect](https://github.com/dario81/clip-detect/blob/main/README.it.md#installazione):

   <img src="docs/images/it/clip-detect.png" width="430" alt="L'indirizzo dell'app in Clip Detect">

L'indirizzo nelle immagini è solo un esempio: usa quello del tuo registro.

## Opzioni

| Opzione | Predefinito | Significato |
|---|---|---|
| Modello | `rf-detr-n` | Vedi [Modelli](#modelli). Uno nuovo viene scaricato al prossimo avvio e il vecchio eliminato |
| Confidenza minima | 50 | Vale se un programma non indica la sua. Clip Detect invia la propria |
| Oggetti | vuoto | Segnala solo questi, per **tutti** i programmi che usano l'app. Vuoto significa tutti |
| Thread del processore | 2 | Thread usati per un'immagine |
| Dettaglio del registro | `info` | Quanti dettagli scrivere nel registro |

<details><summary>Mostra la pagina</summary>

<img src="docs/images/it/options.png" width="600" alt="Le opzioni dell'app">

</details>

Con Clip Detect conviene lasciare vuoto **Oggetti** e sceglierli lì, telecamera per telecamera.

## Modelli

Il primo modello va bene per quasi tutte le case. Questi valori sono misurati su un AMD Ryzen 7
5825U con 2 thread e tre foto: servono a confrontare i modelli, non a conoscere il tempo sul tuo
computer.

| Modello | Tempo per un'immagine | Rispetto a `rf-detr-n` | Memoria |
|---|---|---|---|
| `rf-detr-n` | 0,2 s | 1× | 270 MB |
| `rt-detrv2-s` | 0,4 s | 2× | 310 MB |
| `rf-detr-s` | 0,5 s | 2,3× | 490 MB |
| `rt-detrv2-ms` | 0,6 s | 3× | 400 MB |
| `rf-detr-m` | 0,7 s | 3,5× | 570 MB |
| `rt-detrv2-m` | 0,8 s | 4× | 570 MB |

Su un Intel N100 `rf-detr-n` impiega circa 0,5 secondi. Tutti e sei i modelli hanno trovato la persona
in tutte e tre le foto. Con `rf-detr-n`, passare da 1 a 2 thread ha ridotto il tempo da 0,36 a 0,2
secondi, mentre 4 thread hanno aggiunto poco (0,17).

I modelli `rt-detrv2` usano alcuni nomi diversi, per esempio `motorbike` invece di `motorcycle`.

## Esempi

### Con Clip Detect

È il modo più semplice: Clip Detect prende le immagini dalle telecamere, chiede a questa app cosa
contengono e dà la risposta alle automazioni. Guarda i suoi
[esempi](https://github.com/dario81/clip-detect/blob/main/docs/examples.it.md): avvisi con la foto,
una plancia, il conteggio delle auto e altro.

### Seguire l'app con dei sensori

Questi sensori funzionano con la porta chiusa. Sostituisci l'indirizzo con quello del tuo registro,
aggiungi il testo a `configuration.yaml` e riavvia Home Assistant:

```yaml
rest:
  - resource: http://local-blue-onyx:32168/prometheus
    scan_interval: 300
    sensor:
      - name: Blue Onyx analysis time
        unit_of_measurement: ms
        state_class: measurement
        value_template: "{{ value | regex_findall('blueonyx_inference_ms_avg ([0-9]+)') | first | default(0) }}"
      - name: Blue Onyx requests
        state_class: total_increasing
        value_template: "{{ value | regex_findall('blueonyx_requests_total ([0-9]+)') | first | default(0) }}"
```

Se il tempo di analisi aumenta, il processore è occupato.

### Da un altro programma

Qualsiasi programma compatibile con CodeProject.AI o DeepStack può usare l'indirizzo dell'app. Se si
trova su un altro computer, prima [apri la porta](#pagina-web-e-sicurezza). Per provare da un terminale:

```sh
curl -F "image=@foto.jpg" -F "min_confidence=0.6" \
  http://IL-TUO-HOME-ASSISTANT:32168/v1/vision/detection
```

La risposta (abbreviata) elenca ogni oggetto con la sua posizione in pixel:

```json
{
  "success": true,
  "predictions": [
    {
      "label": "person",
      "confidence": 0.88385147,
      "x_min": 451, "y_min": 265, "x_max": 522, "y_max": 490
    }
  ],
  "count": 1,
  "inferenceMs": 283
}
```

## Pagina web e sicurezza

Blue Onyx ha una pagina web per prove e statistiche. **Non ha password**, e chi la raggiunge può
cambiarne le impostazioni. Per questo la porta è chiusa. **A Clip Detect non serve.**

Per aprirla in una rete di cui ti fidi:

1. In **Configurazione**, sezione **Rete**, attiva **Mostra porte disabilitate**.
2. Scrivi `32168`, salva e riavvia l'app.
3. Vai a `http://IL-TUO-HOME-ASSISTANT:32168`.

<img src="docs/images/it/network.png" width="600" alt="La sezione della rete con la porta chiusa">

In **Image Test** scegli una foto JPEG e premi **Single Detection**:

<img src="docs/images/test-page.png" width="600" alt="La pagina di prova con una persona trovata">

Quando hai finito, svuota il campo e riavvia l'app per chiudere la porta. Non renderla mai
raggiungibile da internet. Le modifiche fatte nella pagina web si perdono al riavvio successivo: usa
le opzioni dell'app.

## Problemi

| Problema | Cosa fare |
|---|---|
| L'app si ferma al primo avvio | Il modello non è stato scaricato. Controlla internet e riavviala |
| `does not know the object "..."` | Un oggetto nelle opzioni ha il nome sbagliato. Il registro elenca quelli validi, in inglese: `person`, non `persona` |
| Clip Detect non raggiunge il server | Copia l'indirizzo dal registro, con `http://` e `:32168`, e controlla che l'app sia in esecuzione |
| È lenta | Usa `rf-detr-n` e prova 3 o 4 thread se il processore ha almeno 4 core |
| Qualcosa non viene trovato | Prova un modello più grande, o abbassa la sicurezza minima nel programma che invia le foto |

## Limiti

- Usa solo il processore, non la scheda grafica.
- Funziona solo su `amd64`, quindi non su Raspberry Pi.
- Blue Onyx è in sola manutenzione: l'autore corregge i problemi ma non aggiunge funzioni.

## Licenza

[MIT](LICENSE). Le foto degli esempi sono [CC0](docs/images/SOURCES.md).
