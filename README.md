# Zavorra

Trova cosa parte da solo a ogni accensione del PC e non serve a niente. Doppio clic, guarda l'elenco, spegni quello che vuoi.

Windows fa partire in sottofondo decine di programmi senza dirtelo: servizi, attività pianificate, voci di avvio. Ognuno pesa un po', anche quando non lo stai usando. Zavorra li elenca tutti, dice chi li ha messi lì e cosa sono in italiano semplice, e lascia a te la scelta di quali spegnere - con un interruttore sempre reversibile: niente viene cancellato per sempre.

Non tocca mai nulla firmato da Microsoft: quello è Windows stesso, non zavorra.

## Uso

```
1. scarica i file nella stessa cartella
2. doppio clic su ZAVORRA.bat
3. concedi i permessi di amministratore
4. scegli: 1 scansiona e alleggerisci · 2 ripristina tutto · 0 esci
```

`Crea-collegamento.bat` mette l'icona sul Desktop.

Alla scansione, per ogni voce trovata vedi chi l'ha firmata e cosa fa (se è nell'archivio di programmi conosciuti). Prima di decidere puoi farti mostrare quanto pesano *davvero*: Zavorra osserva CPU e memoria per un minuto mentre continui a usare il PC, e distingue chi sta fermo con un picco isolato ogni tanto da chi lavora di continuo - una scansione singola non mostra questa differenza. Poi scrivi i numeri di quelle che vuoi spegnere, o premi INVIO per non toccare nulla.

## Cosa guarda

- **Servizi** avviati automaticamente, non firmati da Microsoft
- **Attività pianificate** che partono all'accensione o all'accesso, non firmate da Microsoft
- **Voci di avvio automatico** nel registro e nella cartella Avvio, non firmate da Microsoft

## Reversibilità

La prima volta che spegni qualcosa, Zavorra salva lo stato originale in `%LOCALAPPDATA%\Zavorra\backup-zavorra.json` - e non lo sovrascrive mai più, anche se riusi Zavorra piu' volte. L'opzione **[2] Ripristina tutto** rimette ogni cosa esattamente come l'ha trovata la prima volta.

## Perché non è un `.exe`

Un eseguibile non firmato che tocca servizi e avvio automatico fa scattare gli avvisi di Windows e nasconde cosa fa. Qui il codice è un file di testo: leggibile riga per riga prima di eseguirlo, con i permessi di amministratore che gli dai.

## Limiti

L'archivio dei programmi conosciuti è piccolo e cresce nel tempo: per molte voci vedrai solo chi le ha firmate, senza una spiegazione di cosa facciano davvero - in quel caso, cerca il nome online prima di decidere. L'osservazione nel tempo funziona solo per le voci che hanno un programma già in esecuzione al momento della scansione: una voce del tutto ferma non mostra numeri, solo che parte da sola all'avvio.

## Requisiti

Windows 10/11, PowerShell 5.1 (incluso), permessi di amministratore per spegnere o riaccendere qualcosa.

---

MIT · by lozy
