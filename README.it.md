# Blue Onyx per Home Assistant

Un'app di Home Assistant che esegue [Blue Onyx](https://github.com/xnorpx/blue-onyx), un servizio
locale che riconosce oggetti nelle immagini, usando il processore. È pensata per
[Clip Detect](https://github.com/dario81/clip-detect) e funziona con qualsiasi programma capace
di inviare immagini a un indirizzo Blue Onyx o CodeProject.AI.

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
