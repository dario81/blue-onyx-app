# Blue Onyx per Home Assistant

Un'app di Home Assistant che esegue [Blue Onyx](https://github.com/xnorpx/blue-onyx), un servizio
locale che riconosce oggetti nelle immagini, usando il processore. È pensata per
[Clip Detect](https://github.com/dario81/clip-detect) e funziona con qualsiasi programma capace
di inviare immagini a un indirizzo Blue Onyx o CodeProject.AI.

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

Serve Home Assistant OS su un computer Intel o AMD a 64 bit.

1. Apri **Impostazioni > App > Negozio**.
2. Nel menu in alto a destra scegli **Repository** e aggiungi
   `https://github.com/dario81/blue-onyx-app`.
3. Installa **Blue Onyx** e avviala.
4. Nel **Registro** aspetta `Detector ready`. Lì trovi anche l'indirizzo da inserire in Clip Detect.

Home Assistant costruisce l'app sul tuo computer dai file ufficiali di Blue Onyx, controllandone
l'integrità. Al primo avvio scarica il modello (da 80 a 140 MB), poi funziona senza internet.

## Sicurezza

La pagina web di Blue Onyx **non ha password**, quindi la porta è chiusa. Clip Detect funziona
lo stesso. Aprila solo in una rete di cui ti fidi e non renderla mai raggiungibile da internet.

## Limiti

- Usa solo il processore, non la scheda grafica.
- Funziona solo su `amd64`, quindi non su Raspberry Pi.
- Blue Onyx è in sola manutenzione: l'autore corregge i problemi ma non aggiunge funzioni.

## Licenza

[MIT](LICENSE)
