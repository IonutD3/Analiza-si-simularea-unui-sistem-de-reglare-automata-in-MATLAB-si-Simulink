# Analiza și simularea unui sistem de reglare automată în MATLAB și Simulink
# Analysis and Simulation of an Automatic Control System in MATLAB and Simulink

---

## 🇷🇴 Română

### 1. Descrierea proiectului

Acest proiect prezintă analiza și simularea unui sistem de reglare automată în **MATLAB** și **Simulink**, atât în domeniul continuu, cât și în domeniul discret.

Sistemul este analizat în buclă deschisă și în buclă închisă, fiind urmărite principalele caracteristici de stabilitate și performanță.

Pentru discretizarea sistemului continuu se utilizează **metoda Tustin (transformarea biliniară)**.

Proiectul urmărește compararea comportamentului sistemului continuu cu cel al sistemului discret și evidențierea influenței perioadei de eșantionare asupra preciziei discretizării.

---

### 2. Obiective

Principalele obiective ale proiectului sunt:

- determinarea funcției de transfer în buclă deschisă;
- determinarea funcției de transfer în buclă închisă;
- verificarea funcției de transfer obținute cu `feedback()`;
- discretizarea sistemului prin metoda Tustin;
- reprezentarea sistemului în spațiul stărilor;
- determinarea polilor și zerourilor;
- verificarea stabilității sistemului continuu;
- verificarea stabilității sistemului discret;
- determinarea polului dominant;
- determinarea constantei de timp dominante;
- analiza răspunsului la semnal treaptă;
- determinarea timpului de creștere;
- determinarea suprareglajului;
- determinarea timpului de stabilizare;
- determinarea valorii de vârf;
- determinarea valorii finale;
- calcularea erorii staționare;
- calcularea erorii de urmărire;
- calcularea erorii absolute maxime dintre sistemul continuu și cel discret;
- calcularea erorii RMS;
- calcularea indicatorilor IAE și ISE;
- analiza în frecvență prin diagrama Bode;
- determinarea marginilor de stabilitate;
- analizarea influenței perioadei de eșantionare;
- determinarea unei perioade de eșantionare recomandate;
- generarea unor concluzii automate.

---

### 3. Modelul sistemului

Funcția de transfer a părții fixe este:

$$
H_F(s)=\frac{4}{s(3s+1)}
$$

Factorul de reacție utilizat în MATLAB este:

$$
K_T=2
$$

Pentru reacție negativă, funcția de transfer în buclă închisă este:

$$
H_V(s)=\frac{H_F(s)}{1+K_T H_F(s)}
$$

În MATLAB, aceasta este implementată folosind:

```matlab
Hf = tf(numarator, numitor);
Hv = feedback(Hf, Kt);
```

Perioada de eșantionare utilizată inițial este:

`Ts = 0.1;`

iar timpul total de simulare este:

`Tfinal = 10;`

---

### 4. Discretizarea prin metoda Tustin

Sistemul continuu este discretizat utilizând metoda Tustin:

`Hvd = c2d(Hv, Ts, 'tustin');`

Metoda Tustin se bazează pe transformarea biliniară:

$$ s=\frac{2}{T_s}\frac{z-1}{z+1} $$

Această metodă permite transformarea modelului continuu într-un model discret și este utilizată frecvent în proiectarea sistemelor de control digitale.

În proiect sunt discretizate atât sistemul în buclă închisă, cât și sistemul în buclă deschisă.

---

### 5. Reprezentarea în spațiul stărilor

Pentru sistemul în buclă închisă se determină matricele:

$$ A,\ B,\ C,\ D $$

folosind:

`[A, B, C, D] = tf2ss(num, den);`

Aceste matrice definesc reprezentarea:

$$ \dot{x}=Ax+Bu $$ $$ y=Cx+Du $$

Aceeași procedură este utilizată și pentru sistemul în buclă deschisă.

---

### 6. Analiza polilor și zerourilor

Programul determină polii și zerourile sistemului cu:

```
poli = pole(Hv);
zerouri = zero(Hv);
```

Poziția polilor este utilizată pentru verificarea stabilității.

Pentru sistemul continuu, condiția de stabilitate este:

$$ Re(p_i)<0 $$

Pentru sistemul discret, condiția de stabilitate este:

$$ |z_i|<1 $$

Programul realizează ambele verificări.

---

### 7. Polul dominant și constanta de timp

Este determinat polul dominant al sistemului, definit ca polul cu partea reală cea mai apropiată de axa imaginară.

Constanta de timp dominantă este aproximată prin:

$$ \tau \approx \frac{1}{|Re(p_d)|} $$

Aceasta este utilizată ulterior pentru estimarea unei perioade de eșantionare potrivite.

---

### 8. Răspunsul la treaptă

Programul analizează răspunsul sistemului la un semnal treaptă unitar.

Sunt determinați următorii indicatori:

- timpul de creștere (`RiseTime`);
- suprareglajul (`Overshoot`);
- timpul de stabilizare (`SettlingTime`);
- valoarea de vârf (`Peak`);
- momentul apariției valorii de vârf (`PeakTime`).

Indicatorii sunt calculați cu:

```
info_cont = stepinfo(Hv);
info_disc = stepinfo(Hvd);
```
---

### 9. Valoarea finală și eroarea staționară

Valoarea finală a sistemului este determinată cu:

`valoare_finala = dcgain(Hv);`

Eroarea staționară pentru o referință unitară este:

$$ e_{ss}=|1-y_{final}| $$

În MATLAB:

`eroare_stationara = abs(1 - valoare_finala);`

Această valoare este calculată atât pentru sistemul continuu, cât și pentru cel discret.

---

### 10. Comparația sistemului continuu cu sistemul discret

Răspunsurile celor două sisteme sunt calculate pentru aceleași momente de timp.

Diferența este:

$$ e_{cd}(t)=y_{continuu}(t)-y_{discret}(t) $$

Programul determină:

Eroarea absolută
$$ e_{abs}(t)=|y_{continuu}(t)-y_{discret}(t)| $$
Eroarea absolută maximă
$$ e_{max}=\max(e_{abs}) $$
Eroarea RMS
$$ e_{RMS}= \sqrt{\frac{1}{N}\sum_{i=1}^{N}e_i^2} $$

Aceste valori permit evaluarea preciziei discretizării prin metoda Tustin.

---

### 11. Indicatorii IAE și ISE

Pentru analiza erorii de urmărire sunt calculați doi indicatori suplimentari.

IAE – Integral Absolute Error
$$ IAE=\int_0^T |e(t)|dt $$

În MATLAB:

`IAE = trapz(t, abs(eroare_urmarire));`

ISE – Integral Squared Error
$$ ISE=\int_0^T e^2(t)dt $$

În MATLAB:

`ISE = trapz(t, eroare_urmarire.^2);`

Valorile mai mici ale acestor indicatori indică, în general, o eroare totală mai redusă pe durata simulării.

---

### 12. Analiza în frecvență

Programul generează diagrama Bode folosind:

`margin(Hv);`

Sunt determinate:

- marginea de amplitudine;
- marginea de fază;
- frecvența asociată marginii de amplitudine;
- frecvența asociată marginii de fază.

Aceste informații permit evaluarea rezervelor de stabilitate ale sistemului.

---

### 13. Influența perioadei de eșantionare

Pentru a analiza influența perioadei de eșantionare, sunt testate trei valori:

```
Ts1 = 0.05;
Ts2 = 0.10;
Ts3 = 0.20;
```

Pentru fiecare valoare se realizează discretizarea prin Tustin și se calculează eroarea RMS față de sistemul continuu.

În general, o perioadă de eșantionare mai mică conduce la o aproximare mai bună a sistemului continuu.

---

### 14. Perioada de eșantionare recomandată

Este utilizată o regulă orientativă:

$$ T_s\approx\frac{\tau}{10} $$

unde $\tau$ reprezintă constanta de timp dominantă.

Programul calculează automat:

`Ts_recomandat = constanta_timp_dominanta / 10;`

Această valoare reprezintă o recomandare orientativă și nu trebuie considerată o condiție universală.

---

### 15. Grafice generate

Programul generează mai multe reprezentări grafice:

1. răspunsul la treaptă al sistemului continuu;
2. răspunsul la treaptă al sistemului discret;
3. comparația continuu-discret;
4. eroarea absolută continuu-discret;
5. eroarea de urmărire;
6. diagrama poli-zero pentru sistemul continuu;
7. diagrama poli-zero pentru sistemul discret;
8. diagrama Bode;
9. influența perioadei de eșantionare asupra erorii RMS;
10. comparația răspunsurilor pentru diferite perioade de eșantionare.

---

### 16. Simulink

Modelul Simulink conține bucla de reacție, planta, elementele de comutație și blocurile de afișare necesare pentru observarea semnalelor. Pentru generarea semnalului periodic au fost utilizate, în modelul original, un semnal de tip Pulse Generator cu amplitudinea 1, perioada 1.1 s și factor de umplere 90%.

---

### 17. Structura proiectului

```text
Analiza-si-simularea-unui-sistem-de-reglare-automata-in-MATLAB-si-Simulink/
│
├── README.md
│
├── matlab/
│   └── analiza_sistem_reglare.m
│
├── simulink/
│   └── model_sistem_reglare.slx
│
└── docs/
    ├── documentatie.pdf
    └── documentatie.docx
```

Fișierul MATLAB conține întregul algoritm de analiză și simulare, iar acest fișier `README.md` prezintă metodologia și obiectivele proiectului.

---

### 18. Cerințe software

Pentru rularea proiectului este necesar:

- MATLAB;
- Simulink;
- Control System Toolbox.

Funcțiile principale utilizate sunt:

```
tf
feedback
c2d
tf2ss
ss
pole
zero
isstable
step
stepinfo
dcgain
pzmap
margin
trapz
```
---

### 19. Diagrama proiectului

```text
Sistem continuu
      │
      ├── Buclă deschisă
      │
      └── Buclă închisă
              │
              ├── Analiză temporală
              ├── Reprezentare state-space
              └── Discretizare Tustin
                       │
                       ▼
              Comparație continuu/discret
```
---

### 20. Cum se rulează proiectul

1. Se deschide MATLAB.
2. Se deschide fișierul:`matlab/analiza_sistem_reglare.m`
3. Se verifică existența Control System Toolbox.
4. Se rulează scriptul.
5. Rezultatele numerice sunt afișate în Command Window.
6. Graficele sunt deschise automat în ferestre separate.
7. Deschide `simulink/model_sistem_reglare.slx` în Simulink și rulează modelul pentru a reproduce simularea.

Pentru modificarea perioadei de eșantionare se poate modifica:

`Ts = 0.1;`

---

### 21. Interpretarea rezultatelor

Un sistem continuu este considerat stabil dacă toți polii săi au partea reală negativă.

Un sistem discret este stabil dacă toți polii săi sunt situați în interiorul cercului unitate.

Pentru discretizare, o eroare RMS mai mică indică o apropiere mai bună între comportamentul sistemului discret și cel continuu.

De asemenea, un suprareglaj redus și un timp de stabilizare mic reprezintă, în general, caracteristici favorabile ale răspunsului tranzitoriu.

---

### 22. Concluzie

Proiectul oferă o analiză completă a unui sistem de reglare automată, pornind de la modelul continuu și continuând cu discretizarea prin metoda Tustin.

Prin compararea răspunsurilor continuu și discret se poate evalua efectul discretizării și influența perioadei de eșantionare.

Analiza polilor, zerourilor, răspunsului la treaptă, erorilor, indicatorilor IAE și ISE, precum și analiza Bode oferă o imagine de ansamblu asupra stabilității și performanțelor sistemului.

---

## 🇬🇧 English

### 1. Project Description

This project presents the analysis and simulation of an automatic control system in MATLAB and Simulink, both in the continuous-time and discrete-time domains.

The system is analyzed in open-loop and closed-loop configurations, with emphasis on stability and performance characteristics.

The continuous-time system is discretized using the Tustin method (bilinear transformation).

The project compares the behavior of the continuous and discrete systems and investigates the influence of the sampling period on the accuracy of the discretization.

---

### 2. Objectives

The main objectives of the project are:

- determining the open-loop transfer function;
- determining the closed-loop transfer function;
- verifying the transfer function obtained using `feedback()`;
- discretizing the system using the Tustin method;
- obtaining the state-space representation;
- determining poles and zeros;
- checking continuous-time stability;
- checking discrete-time stability;
- determining the dominant pole;
- determining the dominant time constant;
- analyzing the step response;
- determining the rise time;
- determining the overshoot;
- determining the settling time;
- determining the peak value;
- determining the final value;
- calculating the steady-state error;
- calculating the tracking error;
- calculating the maximum absolute difference between the continuous and discrete responses;
- calculating the RMS error;
- calculating the IAE and ISE performance indices;
- performing frequency-domain analysis using the Bode diagram;
- determining stability margins;
- analyzing the influence of the sampling period;
- estimating a recommended sampling period;
- generating automatic conclusions.

---

### 3. System Model

The transfer function of the fixed part is:

$$ H_F(s)=\frac{4}{s(3s+1)} $$

The feedback factor used in MATLAB is:

$$ K_T=2 $$

For negative feedback, the closed-loop transfer function is:

$$ H_V(s)=\frac{H_F(s)}{1+K_T H_F(s)} $$

In MATLAB:

```
Hf = tf(numarator, numitor);
Hv = feedback(Hf, Kt);
```

The initial sampling period is:

`Ts = 0.1;`

and the total simulation time is:

`Tfinal = 10;`

---

### 4. Tustin Discretization

The continuous-time system is discretized using the Tustin method:

`Hvd = c2d(Hv, Ts, 'tustin');`

The Tustin method is based on the bilinear transformation:

$$ s=\frac{2}{T_s}\frac{z-1}{z+1} $$

This transformation converts the continuous-time model into a discrete-time model and is widely used in digital control system design.

Both the open-loop and closed-loop systems are discretized in the project.

---

### 5. State-Space Representation

The closed-loop system is converted into state-space form using:

`[A, B, C, D] = tf2ss(num, den);`

The resulting model is:

$$ \dot{x}=Ax+Bu $$ $$ y=Cx+Du $$

The same procedure is applied to the open-loop system.

---

### 6. Poles and Zeros

The poles and zeros are determined using:

```
poli = pole(Hv);
zerouri = zero(Hv);
```

For the continuous-time system, stability requires:

$$ Re(p_i)<0 $$

For the discrete-time system, stability requires:

$$ |z_i|<1 $$

Both conditions are checked automatically by the program.

---

### 7. Dominant Pole and Time Constant

The dominant pole is selected as the pole whose real part is closest to the imaginary axis.

The dominant time constant is approximated by:

$$ \tau\approx\frac{1}{|Re(p_d)|} $$

This value is also used to estimate a suitable sampling period.

---

### 8. Step Response

The system response to a unit-step input is analyzed.

The following performance indicators are obtained:

- rise time (`RiseTime`);
- overshoot (`Overshoot`);
- settling time (`SettlingTime`);
- peak value (`Peak`);
- peak time (`PeakTime`).

They are calculated using:

```
info_cont = stepinfo(Hv);
info_disc = stepinfo(Hvd);
```
---

### 9. Final Value and Steady-State Error

The final value of the system is calculated using:

`valoare_finala = dcgain(Hv);`

For a unit reference, the steady-state error is:

$$ e_{ss}=|1-y_{final}| $$

In MATLAB:

`eroare_stationara = abs(1 - valoare_finala);`

The same calculation is performed for the discrete system.

---

### 10. Continuous vs. Discrete Comparison

Both responses are calculated at the same time instants.

The difference between the two responses is:

$$ e_{cd}(t)=y_{continuous}(t)-y_{discrete}(t) $$

The program calculates:

Absolute Error
$$ e_{abs}(t)=|y_{continuous}(t)-y_{discrete}(t)| $$
Maximum Absolute Error
$$ e_{max}=\max(e_{abs}) $$
RMS Error
$$ e_{RMS}= \sqrt{\frac{1}{N}\sum_{i=1}^{N}e_i^2} $$

These measures are used to evaluate the accuracy of the Tustin discretization.

---

### 11. IAE and ISE Performance Indices

Two additional error-performance indices are calculated.

IAE – Integral Absolute Error
$$ IAE=\int_0^T |e(t)|dt $$

MATLAB implementation:

`IAE = trapz(t, abs(eroare_urmarire));`

ISE – Integral Squared Error
$$ ISE=\int_0^T e^2(t)dt $$

MATLAB implementation:

`ISE = trapz(t, eroare_urmarire.^2);`

Lower values generally indicate a smaller accumulated tracking error.

---

### 12. Frequency-Domain Analysis

The Bode diagram is generated using:

`margin(Hv);`

The following quantities are obtained:

gain margin;
phase margin;
gain crossover frequency;
phase crossover frequency.

These parameters provide information about the stability reserves of the system.

---

### 13. Sampling Period Influence

Three sampling periods are investigated:

```
Ts1 = 0.05;
Ts2 = 0.10;
Ts3 = 0.20;
```

For each sampling period, the system is discretized using the Tustin method and its RMS error relative to the continuous system is calculated.

In general, reducing the sampling period results in a more accurate approximation of the continuous-time system.

---

### 14. Recommended Sampling Period

An approximate rule is used:

$$ T_s\approx\frac{\tau}{10} $$

where $\tau$ is the dominant time constant.

The program calculates:

`Ts_recomandat = constanta_timp_dominanta / 10;`

This value is only an engineering guideline and should not be considered a universal requirement.

---

### 15. Generated Figures

The program generates several graphical representations:

1. continuous-time step response;
2. discrete-time step response;
3. continuous vs. discrete response;
4. absolute continuous-discrete error;
5. tracking error;
6. continuous-time pole-zero map;
7. discrete-time pole-zero map;
8. Bode diagram;
9. RMS error versus sampling period;
10. comparison of responses for different sampling periods.

---

### 16. Simulink

The Simulink model contains the feedback loop, plant, switching elements and scopes required to observe the main signals. In the original model, a Pulse Generator is used with amplitude 1, period 1.1 s and pulse width 90%.

---

### 17. Project Structure

```text
Analiza-si-simularea-unui-sistem-de-reglare-automata-in-MATLAB-si-Simulink/
│
├── README.md
│
├── matlab/
│   └── analiza_sistem_reglare.m
│
├── simulink/
│   └── model_sistem_reglare.slx
│
└── docs/
    ├── documentatie.pdf
    └── documentatie.docx
```

The MATLAB file contains the complete analysis and simulation algorithm, while this `README.md` file documents the methodology and project objectives.

---

### 18. Software Requirements

The project requires:

- MATLAB;
- Simulink;
- Control System Toolbox.

The main MATLAB functions used are:

```
tf
feedback
c2d
tf2ss
ss
pole
zero
isstable
step
stepinfo
dcgain
pzmap
margin
trapz
```
---

### 19. Project diagram

```text
Continuous System
│
├── Open-Loop
│
└── Closed-Loop
          │
          ├── Time-Domain Analysis
          ├── State-Space Representation
          └── Tustin Discretization
               │
               ▼
          Continuous/Discrete Comparison
```
---

### 20. How to Run the Project

1. Open MATLAB.
2. Open:`matlab/analiza_sistem_reglare.m`
3. Make sure Control System Toolbox is installed.
4. Run the script.
5. Numerical results will be displayed in the Command Window.
6. The generated plots will open automatically.
7. Open `simulink/model_sistem_reglare.slx` in Simulink and run the model to reproduce the simulation.

The sampling period can be modified using:
`Ts = 0.1;`

---

### 21. Results Interpretation

A continuous-time system is stable if all poles have negative real parts.

A discrete-time system is stable if all poles are located inside the unit circle.

For discretization, a smaller RMS error indicates a better approximation of the continuous-time system.

A lower overshoot and shorter settling time generally indicate a more favorable transient response.

---

### 22. Conclusion

This project provides a complete analysis of an automatic control system, starting from the continuous-time model and continuing with discretization using the Tustin method.

By comparing the continuous and discrete responses, the effect of discretization and the influence of the sampling period can be evaluated.

The analysis of poles, zeros, step response, errors, IAE, ISE, and Bode stability margins provides an overall evaluation of the stability and performance of the control system.

---

## 👤 Autor / Author

**IonutD**

