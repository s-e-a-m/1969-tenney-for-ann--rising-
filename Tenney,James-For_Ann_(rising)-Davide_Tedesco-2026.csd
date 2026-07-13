<CsoundSynthesizer>

/* ==========================================================================
   FOR ANN (RISING) - James Tenney (1969)
   Realizzazione completa in Csound, basata sulla descrizione tecnica di
   Tom Erbe (http://musicweb.ucsd.edu/~terbe/wordpress/?p=131), che curo'
   la versione definitiva per il CD "Selected Works 1961-1969".

   Principio della composizione (interamente contenuto in questo file,
   nessun software esterno):

   - 240 "sweep" (glissandi) di onda sinusoidale.
   - Ogni sweep dura 37.8 secondi e sale di 9 ottave, da A0 (27.5 Hz)
     ad A9 (14080 Hz) - 4.2 secondi per ottava.
   - Ogni sweep ha un inviluppo di ampiezza trapezoidale:
       - sale da 0 a 1 nelle prime 2 ottave  (8.4 s)
       - resta a 1 per le 5 ottave centrali  (21.0 s)
       - scende da 1 a 0 nelle ultime 2 ottave (8.4 s)
     8.4 + 21.0 + 8.4 = 37.8 s (coerente con le 9 ottave totali).
   - Un nuovo sweep parte ogni 2.8 secondi.
   - Poiche' ogni sweep percorre la stessa curva esponenziale (4.2 s/ottava)
     ma gli sweep entrano sfalsati di 2.8 s, la differenza istantanea di
     intonazione fra sweep consecutivi e' sempre di 2.8/4.2 = 2/3 di ottava,
     cioe' una sesta minore in 12-TET (8 semitoni) - esattamente come
     descritto da Tenney/Erbe. Non e' quindi necessario (ne' e' previsto
     nell'esempio originale) trasporre manualmente ogni nota: la sesta
     minore emerge automaticamente dallo sfasamento temporale.
   - Con sweep di 37.8 s che entrano ogni 2.8 s, ci sono sempre fra le 13 e
     le 14 voci sovrapposte contemporaneamente (37.8/2.8 = 13.5), in linea
     con quanto riportato dalla letteratura sul brano (12-15 voci udibili
     contemporaneamente).
   - Durata totale: 240 ingressi * 2.8 s + 37.8 s di coda finale = 709.8 s
     (11:49.8), come indicato nell'articolo di Tom Erbe.

   Lo score non e' scritto a mano nota per nota: viene generato
   internamente dall'orchestra stessa (istr 100) con un ciclo a i-rate che
   schedula le 240 istanze dell'istr 1 tramite event_i. Tutto avviene
   dentro Csound.
   ========================================================================== */

<CsOptions>
; Rendering offline su file WAV, 44100 Hz, float a 32 bit.
-o for_ann_rising.wav -W -f -d
</CsOptions>

<CsInstruments>

sr      = 44100
ksmps   = 32
nchnls  = 2
0dbfs   = 1

; ---- parametri globali del brano --------------------------------------
giNumSweeps  = 240        ; numero totale di sweep
giOnsetGap   = 2.8        ; secondi fra un ingresso e il successivo
giOctaves    = 9          ; ottave percorse da ogni sweep (A0 -> A9)
giSecPerOct  = 4.2        ; secondi per ottava
giSweepDur   = giOctaves * giSecPerOct     ; 37.8 s
giFreqLow    = 27.5       ; A0
giFreqHigh   = giFreqLow * 2^giOctaves     ; A9 = 14080 Hz
giAttackOct  = 2          ; ottave di attacco (fade-in)
giSustOct    = giOctaves - 2*giAttackOct   ; ottave centrali a volume pieno
giAttackDur  = giAttackOct * giSecPerOct   ; 8.4 s
giSustDur    = giSustOct  * giSecPerOct    ; 21.0 s
giAmp        = 0.055      ; ampiezza di picco per singola voce
                           ; (fino a ~14 voci sovrapposte -> somma sicura sotto 0dBFS)

; ---- tavola d'onda: sinusoide pura -------------------------------------
giSine  ftgen 0, 0, 65536, 10, 1

; ==========================================================================
; INSTR 1 - un singolo sweep ("glissando") di For Ann (rising)
;   p4 = pan (0 = sinistra, 1 = destra), usato solo per dare un minimo di
;        spazialita' alla resa: nell'originale il brano e' mono.
; ==========================================================================
instr 1
    ; Inviluppo trapezoidale e curva di frequenza calcolati A-RATE
    ; (equivalente moderno del ksmps=1/kr=sr usato nell'originale del 1991,
    ; per garantire uno sweep continuo e privo di "gradini" senza dover
    ; forzare l'intera orchestra a controllo per-campione).
    aenv  linseg  0, giAttackDur, 1, giSustDur, 1, giAttackDur, 0
    afreq expon   giFreqLow, giSweepDur, giFreqHigh
    a1    oscili  aenv * giAmp, afreq, giSine

    ; leggerissima spazializzazione stereo, costante per ogni voce
    ipan  = p4
    aL    = a1 * sqrt(1 - ipan)
    aR    = a1 * sqrt(ipan)
            outs aL, aR
endin

; ==========================================================================
; INSTR 100 - generatore dello score: schedula le 240 istanze dell'istr 1
;   Viene invocato una sola volta all'istante 0 (vedi sezione <CsScore>).
;   Interamente a i-rate: nessuna nota e' scritta a mano.
; ==========================================================================
instr 100
    iN    init 0
sweeploop:
    iStart = iN * giOnsetGap
    ; alterna leggermente il pan da sweep a sweep (0.15 <-> 0.85)
    iPan  = 0.15 + 0.7 * (iN % 2)
            event_i "i", 1, iStart, giSweepDur, iPan
    iN    = iN + 1
    if (iN < giNumSweeps) igoto sweeploop
endin

</CsInstruments>

<CsScore>
; avvia il generatore dello score: unico evento scritto esplicitamente
i 100 0 0.01
e
</CsScore>

</CsoundSynthesizer>
