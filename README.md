# Regressione lineare, polinomiale e con basi logaritmiche radiali in MATLAB

Tre modelli di regressione stimati con i minimi quadrati e scelti con la validazione incrociata, provati su dati generati e sul dataset Auto MPG. È il progetto del corso *Statistics* della laurea magistrale in Matematica all'Università degli Studi di Catania (anno accademico 2025-2026), svolto da Francesco Crimi e Federico Strano.

Tutti i modelli sono scritti da zero: niente `fitlm` né `polyfit`, ma la matrice di disegno costruita a mano e il sistema delle equazioni normali risolto con l'operatore `\` di MATLAB.

> **English summary.** Linear, polynomial and log-radial-basis regression written from scratch in MATLAB (least squares via the normal equations, no `fitlm` or `polyfit`). The polynomial degree and the number of basis functions are chosen by repeated 80/20 hold-out validation. The models are tested on synthetic data and on the Auto MPG dataset (car fuel efficiency against weight, then against weight and model year). Code, comments and report are in Italian.

![Regressione polinomiale di grado 2 sull'efficienza delle auto](figure/reg_pol_auto.png)

## I modelli

| Modello | Forma | Iperparametro |
| --- | --- | --- |
| Lineare | $y = a_0 + a_1 x$ (un piano con due variabili) | nessuno |
| Polinomiale | $y = a_0 + a_1 x + \dots + a_k x^k$ | grado $k$ |
| Basi logaritmiche radiali | $y = a_0 + \sum_{m=1}^{K} a_m \log\left(\lvert x - x_m \rvert + 1\right)$, con centri $x_m$ equispaziati | numero di basi $K$ |

Con due variabili il polinomio è additivamente separabile, $p(x, y) = c + \sum_{i=1}^{k} a_i x^i + \sum_{i=1}^{k} b_i y^i$, e le basi radiali usano la distanza euclidea nel piano.

**Scelta dell'iperparametro.** Per ogni grado (o numero di basi) i dati vengono divisi 100 volte a caso: l'80% per stimare il modello e il 20% per misurare l'errore quadratico medio (MSE) di test. Si sceglie il valore con l'MSE medio più basso.

## Dati

- **Esempio 1, dati generati.** 100 punti con $x$ equispaziato in $[0{,}5,\ 50]$ e $y = 5 \log x + 2 + 1{,}8\,\varepsilon$, con $\varepsilon$ gaussiano standard.
- **Esempi 2 e 3, Auto MPG.** Il dataset [Auto MPG](https://archive.ics.uci.edu/dataset/9/auto+mpg) dell'UCI Machine Learning Repository (R. Quinlan, 1993), con 398 auto. Il file `auto-mpg.xlsx` è una versione convertita in unità metriche e con le colonne in italiano: efficienza in km/l, cilindrata in cc, peso in kg. Il peso è normalizzato in $[0, 1]$.

## Risultati

MSE di ogni modello, calcolato su tutti i dati con l'iperparametro scelto dalla validazione incrociata:

| Esempio | Lineare | Polinomiale | Basi logaritmiche radiali |
| --- | ---: | ---: | ---: |
| 1. Dati generati | 8,1542 | 3,7574 (grado 6) | 3,8350 ($K = 4$) |
| 2. Efficienza in funzione del peso | 3,3845 | 3,1341 (grado 2) | 3,1356 ($K = 2$) |
| 3. Efficienza in funzione di peso e anno | 2,1156 | 1,4645 (grado 4) | 1,3798 ($K = 45$) |

### Esempio 1: dati generati

La retta non coglie la curvatura logaritmica dei dati (coefficiente di Pearson $r = 0{,}7970$). La validazione incrociata sceglie il grado 6 per il polinomio (MSE medio di test 4,3579) e 4 basi per il modello logaritmico (4,2542). Contro le attese, il polinomio risulta di poco migliore del modello logaritmico.

| Lineare | Polinomiale, grado 6 | Basi logaritmiche, $K = 4$ |
| --- | --- | --- |
| <img src="figure/reg_lin_tesi.png" alt="Regressione lineare sui dati generati" width="100%"> | <img src="figure/reg_pol_tesi.png" alt="Regressione polinomiale sui dati generati" width="100%"> | <img src="figure/reg_log_tesi.png" alt="Regressione logaritmica sui dati generati" width="100%"> |

| Polinomi di grado 2-10 | MSE medio di test in funzione del grado |
| --- | --- |
| <img src="figure/reg_misto_tesi.png" alt="Polinomi di grado 2-10 sui dati generati" width="100%"> | <img src="figure/mse_pol_tesi.png" alt="MSE in funzione del grado, dati generati" width="100%"> |

### Esempio 2: efficienza in funzione del peso

Sui dati reali il grado ottimo è 2 (MSE medio di test 3,1666): oltre, l'errore cresce e al grado 10 supera quello del modello lineare. Il modello logaritmico migliore usa solo 2 basi (3,1681).

| Lineare | Basi logaritmiche, $K = 2$ |
| --- | --- |
| <img src="figure/reg_lin_auto.png" alt="Regressione lineare, efficienza e peso" width="100%"> | <img src="figure/reg_log_auto.png" alt="Regressione logaritmica, efficienza e peso" width="100%"> |

| MSE medio di test in funzione del grado | MSE medio di test in funzione del numero di basi |
| --- | --- |
| <img src="figure/mse_pol_auto.png" alt="MSE in funzione del grado, efficienza e peso" width="100%"> | <img src="figure/mse_log_auto.png" alt="MSE in funzione del numero di basi, efficienza e peso" width="100%"> |

### Esempio 3: due variabili

Peso e cilindrata sono fortemente correlati ($r = 0{,}9328$), quindi la cilindrata aggiunge poca informazione. Peso e anno di produzione sono invece poco correlati ($r = -0{,}3065$): il modello finale usa questa coppia. Aggiungere l'anno abbassa l'MSE del modello lineare da 3,3845 a 2,1156.

| Peso e cilindrata | Peso e anno di produzione |
| --- | --- |
| <img src="figure/correlazione_cc.png" alt="Correlazione tra peso e cilindrata" width="100%"> | <img src="figure/correlazione_ap.png" alt="Correlazione tra peso e anno" width="100%"> |

| Piano di regressione | Polinomio separabile di grado 4 |
| --- | --- |
| <img src="figure/reg_lin_ap.png" alt="Piano di regressione su peso e anno" width="100%"> | <img src="figure/reg_pol_ap.png" alt="Polinomio di grado 4 su peso e anno" width="100%"> |

Il polinomio migliore ha grado 4 (MSE medio di test 1,5276). Per le basi logaritmiche l'MSE medio è stabile fino a circa 17 basi, poi oscilla e scende fino al minimo con 45 basi (1,9760), e oltre circa 49 basi cresce rapidamente.

<img src="figure/mse_log_ap_lim.png" alt="MSE in funzione del numero di basi, peso e anno" width="60%">

## Struttura del repository

```
esempio1_dati_generati/    regressione su dati generati
esempio2_una_variabile/    efficienza in funzione del peso (con auto-mpg.xlsx)
esempio3_due_variabili/    efficienza in funzione di due variabili (con auto-mpg.xlsx)
figure/                    figure dei risultati (anche alcune non mostrate qui)
relazione/                 relazione del progetto (PDF)
```

In ogni cartella ci sono uno script per la regressione lineare, uno che disegna i polinomi di vari gradi, uno che sceglie il grado ottimo con la validazione incrociata e uno per le basi logaritmiche radiali. In `esempio3_due_variabili/` c'è anche lo script per i coefficienti di correlazione.

Negli script dell'esempio 3 la seconda variabile si sceglie con la colonna assegnata a `y_raw`: 3 per la cilindrata, 7 per l'anno di produzione. La cilindrata va normalizzata, l'anno no; i commenti indicano quali righe attivare. Oggi lo script lineare e quello dei polinomi di vari gradi usano la cilindrata, quello del grado ottimo e quello logaritmico usano l'anno.

## Requisiti e uso

Serve MATLAB R2021a o successivo, senza toolbox aggiuntivi. Apri MATLAB dentro la cartella di un esempio ed esegui gli script: quelli degli esempi 2 e 3 leggono `auto-mpg.xlsx` dalla cartella corrente. Il seme casuale è fissato (`rng(0)`), quindi la validazione incrociata dà sempre lo stesso risultato.

## Relazione

La relazione completa, con tutte le figure e le tabelle degli MSE, è in [`relazione/Esempi_di_regressione.pdf`](relazione/Esempi_di_regressione.pdf).

## Autori

Francesco Crimi e Federico Strano, laurea magistrale in Matematica, Università degli Studi di Catania.

## Licenza

Il codice è distribuito con licenza MIT: vedi il file `LICENSE`. Il dataset Auto MPG è dell'UCI Machine Learning Repository (R. Quinlan, 1993, https://doi.org/10.24432/C5859H) ed è distribuito con licenza Creative Commons Attribution 4.0 (CC BY 4.0); il file qui incluso è una versione convertita in unità metriche.
