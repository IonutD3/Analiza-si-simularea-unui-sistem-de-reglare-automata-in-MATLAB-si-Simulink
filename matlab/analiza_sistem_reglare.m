%% ================================================================
% ANALIZA SI SIMULAREA UNUI SISTEM DE REGLARE AUTOMATA
% ================================================================
%
% Programul realizeaza:
%   1. Analiza sistemului in bucla deschisa;
%   2. Analiza sistemului in bucla inchisa;
%   3. Determinarea functiilor de transfer;
%   4. Verificarea functiei de transfer;
%   5. Discretizarea prin metoda Tustin;
%   6. Reprezentarea in spatiul starilor;
%   7. Determinarea polilor si zerourilor;
%   8. Verificarea stabilitatii;
%   9. Determinarea polului dominant;
%  10. Determinarea constantei de timp;
%  11. Raspunsul la treapta;
%  12. Indicatorii de performanta;
%  13. Valoarea finala si eroarea stationara;
%  14. Eroarea de urmarire;
%  15. Comparatia continuu-discret;
%  16. Eroarea absoluta maxima;
%  17. Eroarea RMS;
%  18. Indicatorii IAE si ISE;
%  19. Influenta perioadei de esantionare;
%  20. Analiza in frecventa prin diagrama Bode;
%  21. Marginile de stabilitate;
%  22. Tabel comparativ;
%  23. Concluzii automate.
%
% ================================================================

clear;
clc;
close all;

%% ================================================================
% 1. DATELE SISTEMULUI
% ================================================================

% Functia de transfer a partii fixe este:
%
%                     4
% H_F(s) = -------------------------
%                 s(3s + 1)
%
% Pentru reactie negativa se utilizeaza:
%
%              Hf(s)
% Hv(s) = ----------------
%            1 + Kt*Hf(s)
%
% In MATLAB:
%
% Hv = feedback(Hf,Kt)

numarator = 4;
numitor = [3 1 0];

Kt = 2;                  % factorul de reactie
Ts = 0.1;                % perioada de esantionare [s]
Tfinal = 10;             % timpul total de simulare [s]

% Amplitudinea semnalului treapta.

amplitudine_treapta = 1;

%% ================================================================
% 2. FUNCTIILE DE TRANSFER
% ================================================================

% Functia de transfer in bucla deschisa.

Hf = tf(numarator, numitor);

% Functia de transfer in bucla inchisa.

Hv = feedback(Hf, Kt);

fprintf('\n====================================================\n');
fprintf('              FUNCTII DE TRANSFER\n');
fprintf('====================================================\n');

fprintf('\nFunctia de transfer in bucla deschisa Hf(s):\n');
Hf

fprintf('\nFunctia de transfer in bucla inchisa Hv(s):\n');
Hv

%% ================================================================
% 3. VERIFICAREA TEORETICA A FUNCTIEI DE TRANSFER
% ================================================================

% Pentru reactie negativa:
%
%              Hf(s)
% Hv(s) = ----------------
%            1 + Kt*Hf(s)

Hv_teoretic = minreal(Hf / (1 + Kt * Hf));

% Diferenta dintre cele doua reprezentari.

diferenta_Hv = minreal(Hv - Hv_teoretic);

fprintf('\n====================================================\n');
fprintf('       VERIFICAREA FUNCTIEI DE TRANSFER\n');
fprintf('====================================================\n');

fprintf('\nFunctia obtinuta cu feedback():\n');
Hv

fprintf('\nFunctia obtinuta teoretic:\n');
Hv_teoretic

% Compararea coeficientilor.

[num_Hv, den_Hv] = tfdata(Hv, 'v');
[num_teor, den_teor] = tfdata(Hv_teoretic, 'v');

% Normalizarea coeficientilor.

num_Hv = num_Hv / den_Hv(1);
den_Hv = den_Hv / den_Hv(1);

num_teor = num_teor / den_teor(1);
den_teor = den_teor / den_teor(1);

diferenta_numarator = norm(num_Hv - num_teor);
diferenta_numitor = norm(den_Hv - den_teor);

if diferenta_numarator < 1e-10 && ...
   diferenta_numitor < 1e-10

    disp('Verificare: functiile de transfer coincid.');

else

    disp('Exista diferente intre cele doua reprezentari.');

end

%% ================================================================
% 4. DISCRETIZAREA PRIN METODA TUSTIN
% ================================================================

% Discretizarea sistemului in bucla inchisa.

Hvd = c2d(Hv, Ts, 'tustin');

% Discretizarea sistemului in bucla deschisa.

Hfd = c2d(Hf, Ts, 'tustin');

fprintf('\n====================================================\n');
fprintf('             DISCRETIZARE TUSTIN\n');
fprintf('====================================================\n');

fprintf('\nSistemul discret in bucla inchisa Hvd(z):\n');
Hvd

fprintf('\nSistemul discret in bucla deschisa Hfd(z):\n');
Hfd

%% ================================================================
% 5. REPREZENTAREA IN SPATIUL STARILOR - BUCLA INCHISA
% ================================================================

[num, den] = tfdata(Hv, 'v');

[A, B, C, D] = tf2ss(num, den);

sys = ss(A, B, C, D);

fprintf('\n====================================================\n');
fprintf('       SPATIUL STARILOR - BUCLA INCHISA\n');
fprintf('====================================================\n');

fprintf('\nMatricea A:\n');
disp(A);

fprintf('Matricea B:\n');
disp(B);

fprintf('Matricea C:\n');
disp(C);

fprintf('Matricea D:\n');
disp(D);

%% ================================================================
% 6. REPREZENTAREA IN SPATIUL STARILOR - BUCLA DESCHISA
% ================================================================

[num2, den2] = tfdata(Hf, 'v');

[A2, B2, C2, D2] = tf2ss(num2, den2);

sys2 = ss(A2, B2, C2, D2);

fprintf('\n====================================================\n');
fprintf('       SPATIUL STARILOR - BUCLA DESCHISA\n');
fprintf('====================================================\n');

fprintf('\nMatricea A2:\n');
disp(A2);

fprintf('Matricea B2:\n');
disp(B2);

fprintf('Matricea C2:\n');
disp(C2);

fprintf('Matricea D2:\n');
disp(D2);

%% ================================================================
% 7. POLII SI ZEROURILE SISTEMULUI CONTINUU
% ================================================================

% Determinarea polilor sistemului continuu.

poli = pole(Hv);

% Determinarea zerourilor sistemului continuu.

zerouri = zero(Hv);

fprintf('\n====================================================\n');
fprintf('        POLII SI ZEROURILE - SISTEM CONTINUU\n');
fprintf('====================================================\n');

fprintf('\nPolii sistemului continuu:\n');

for i = 1:length(poli)

    fprintf('Polul %d = %.6f\n', i, poli(i));

end

fprintf('\nZerourile sistemului continuu:\n');

if isempty(zerouri)

    fprintf('Sistemul nu are zerouri finite.\n');

else

    for i = 1:length(zerouri)

        fprintf('Zeroul %d = %.6f\n', i, zerouri(i));

    end

end

%% ================================================================
% 8. VERIFICAREA STABILITATII SISTEMULUI CONTINUU
% ================================================================

% Un sistem continuu este stabil daca toti polii au partea reala
% strict negativa.

if isstable(Hv)

    disp('Sistemul in bucla inchisa este stabil.');

else

    disp('Sistemul in bucla inchisa este instabil.');

end

% Verificare suplimentara direct prin polii sistemului.

if all(real(poli) < 0)

    disp('Verificare prin poli: toti polii au partea reala negativa.');

else

    disp('Verificare prin poli: sistemul nu indeplineste conditia de stabilitate.');

end

%% ================================================================
% 9. POLUL DOMINANT SI CONSTANTA DE TIMP
% ================================================================

% Polul dominant este polul cu partea reala cea mai apropiata
% de axa imaginara.

[~, indice_dominant] = max(real(poli));

pol_dominant = poli(indice_dominant);

% Constanta de timp dominanta:
%
%              1
% tau = - -----------
%           Re(p)

constanta_timp_dominanta = ...
    -1 / real(pol_dominant);

fprintf('\n====================================================\n');
fprintf('        POLUL DOMINANT SI CONSTANTA DE TIMP\n');
fprintf('====================================================\n');

fprintf('Pol dominant: %.6f\n', ...
    pol_dominant);

fprintf('Constanta de timp dominanta: %.6f s\n', ...
    constanta_timp_dominanta);

%% ================================================================
% 10. DIAGRAMA POLI-ZERO - SISTEM CONTINUU
% ================================================================

figure('Name', 'Diagrama poli-zero - continuu');

pzmap(Hv);

grid on;

title('Diagrama poli-zero - sistem continuu');

%% ================================================================
% 11. POLII SI ZEROURILE SISTEMULUI DISCRET
% ================================================================

% Determinarea polilor si zerourilor sistemului discret.

poli_discreti = pole(Hvd);

zerouri_discrete = zero(Hvd);

fprintf('\n====================================================\n');
fprintf('        POLII SI ZEROURILE - SISTEM DISCRET\n');
fprintf('====================================================\n');

fprintf('\nPolii sistemului discret:\n');

for i = 1:length(poli_discreti)

    fprintf('Polul discret %d = %.6f\n', ...
        i, poli_discreti(i));

end

fprintf('\nZerourile sistemului discret:\n');

if isempty(zerouri_discrete)

    fprintf('Sistemul nu are zerouri finite.\n');

else

    for i = 1:length(zerouri_discrete)

        fprintf('Zeroul discret %d = %.6f\n', ...
            i, zerouri_discrete(i));

    end

end

%% ================================================================
% 12. VERIFICAREA STABILITATII SISTEMULUI DISCRET
% ================================================================

% Pentru un sistem discret stabil:
%
%             |z_i| < 1

if isstable(Hvd)

    disp('Sistemul discret este stabil.');

else

    disp('Sistemul discret este instabil.');

end

if all(abs(poli_discreti) < 1)

    disp('Verificare prin poli: toti polii sunt in interiorul cercului unitate.');

else

    disp('Verificare prin poli: sistemul discret nu este stabil.');

end

%% ================================================================
% 13. DIAGRAMA POLI-ZERO - SISTEM DISCRET
% ================================================================

figure('Name', 'Diagrama poli-zero - discret');

pzmap(Hvd);

grid on;

title('Diagrama poli-zero - sistem discret Tustin');

%% ================================================================
% 14. RASPUNSUL LA TREAPTA - SISTEM CONTINUU
% ================================================================

% stepinfo() furnizeaza indicatorii principali ai raspunsului
% la treapta.
%
% Se folosesc:
%   - RiseTime
%   - Overshoot
%   - SettlingTime
%   - Peak
%   - PeakTime
%
% Acesti indicatori sunt disponibili in mod uzual in versiunile
% MATLAB care suporta stepinfo().

info_cont = stepinfo(Hv);

figure('Name', 'Raspuns la treapta - continuu');

step(Hv);

hold on;

yline(amplitudine_treapta, '--', ...
    'Referinta');

grid on;

xlabel('Timp [s]');
ylabel('Amplitudine');

title('Raspunsul la treapta - sistem continuu');

hold off;

%% ================================================================
% 15. RASPUNSUL LA TREAPTA - SISTEM DISCRET
% ================================================================

info_disc = stepinfo(Hvd);

figure('Name', 'Raspuns la treapta - discret');

step(Hvd);

hold on;

yline(amplitudine_treapta, '--', ...
    'Referinta');

grid on;

xlabel('Timp [s]');
ylabel('Amplitudine');

title('Raspunsul la treapta - sistem discret Tustin');

hold off;

%% ================================================================
% 16. VECTORII DE TIMP SI RASPUNSURILE
% ================================================================

% Se folosesc aceleasi momente de timp pentru comparatia
% dintre sistemul continuu si sistemul discret.

t = (0:Ts:Tfinal)';

% Raspunsul sistemului continuu.

y_cont = amplitudine_treapta * ...
    squeeze(step(Hv, t));

% Raspunsul sistemului discret.

y_disc = amplitudine_treapta * ...
    squeeze(step(Hvd, t));

%% ================================================================
% 17. COMPARATIA CONTINUU-DISCRET
% ================================================================

% Diferenta dintre cele doua raspunsuri.

diferenta = ...
    y_cont - y_disc;

figure('Name', 'Comparatie continuu-discret');

plot(t, y_cont, ...
    'LineWidth', 1.5);

hold on;

stairs(t, y_disc, ...
    'LineWidth', 1.1);

yline(amplitudine_treapta, '--', ...
    'Referinta');

grid on;

xlabel('Timp [s]');
ylabel('Amplitudine');

title('Comparatia raspunsului continuu si discret - Tustin');

legend('Continuu', ...
       'Discret Tustin', ...
       'Referinta', ...
       'Location', 'best');

hold off;

%% ================================================================
% 18. EROAREA ABSOLUTA CONTINUU-DISCRET
% ================================================================

% Se calculeaza eroarea absoluta dintre cele doua raspunsuri.

eroare_absoluta = ...
    abs(diferenta);

% Eroarea absoluta maxima.

eroare_absoluta_maxima = ...
    max(eroare_absoluta);

% Determinarea momentului la care apare eroarea maxima.

[~, indice_maxim] = ...
    max(eroare_absoluta);

t_eroare_maxima = ...
    t(indice_maxim);

figure('Name', 'Eroarea absoluta continuu-discret');

plot(t, eroare_absoluta, ...
    'LineWidth', 1.4);

hold on;

plot(t_eroare_maxima, ...
     eroare_absoluta_maxima, ...
     'o', ...
     'MarkerSize', 8);

grid on;

xlabel('Timp [s]');
ylabel('Eroare absoluta');

title('Eroarea absoluta dintre sistemul continuu si discret');

legend('Eroare absoluta', ...
       'Eroare maxima', ...
       'Location', 'best');

hold off;

%% ================================================================
% 19. EROAREA RMS
% ================================================================

% Eroarea RMS este:
%
%                N
% RMS = sqrt( 1/N * sum(e_i^2) )

eroare_RMS = ...
    sqrt(mean(diferenta.^2));

% Eroarea relativa RMS in procente.

eroare_relativa_RMS = ...
    norm(diferenta) / ...
    norm(y_cont) * 100;

fprintf('\n====================================================\n');
fprintf('          DIFERENTA CONTINUU-DISCRET\n');
fprintf('====================================================\n');

fprintf('Timp de simulare: %.3f s\n', ...
    Tfinal);

fprintf('Eroare absoluta maxima: %.6f\n', ...
    eroare_absoluta_maxima);

fprintf('Momentul erorii maxime: %.3f s\n', ...
    t_eroare_maxima);

fprintf('Eroare RMS: %.6f\n', ...
    eroare_RMS);

fprintf('Eroare relativa RMS: %.4f %%\n', ...
    eroare_relativa_RMS);

%% ================================================================
% 20. EROAREA DE URMARIRE
% ================================================================

% Pentru o treapta unitara:
%
%       e(t) = r(t) - y(t)

referinta = ...
    amplitudine_treapta * ones(size(t));

eroare_urmarire = ...
    referinta - y_cont;

figure('Name', 'Eroarea de urmarire');

plot(t, eroare_urmarire, ...
    'LineWidth', 1.4);

hold on;

yline(0, '--');

grid on;

xlabel('Timp [s]');
ylabel('Eroare');

title('Eroarea de urmarire - sistem continuu');

hold off;

%% ================================================================
% 21. INDICATORII IAE SI ISE
% ================================================================

% IAE - Integral Absolute Error:
%
%       IAE = integral |e(t)| dt
%
% ISE - Integral Squared Error:
%
%       ISE = integral e(t)^2 dt

IAE = ...
    trapz(t, abs(eroare_urmarire));

ISE = ...
    trapz(t, eroare_urmarire.^2);

fprintf('\n====================================================\n');
fprintf('             INDICATORI AI ERORII\n');
fprintf('====================================================\n');

fprintf('IAE = %.6f\n', IAE);

fprintf('ISE = %.6f\n', ISE);

%% ================================================================
% 22. VALOAREA FINALA SI EROAREA STATIONARA
% ================================================================

% Valoarea finala a sistemului continuu.

valoare_finala = ...
    dcgain(Hv);

% Eroarea stationara:
%
%       e_ss = |r - y_final|

eroare_stationara = ...
    abs(amplitudine_treapta - ...
        valoare_finala);

% Eroarea stationara exprimata in procente.

eroare_stationara_procente = ...
    eroare_stationara / ...
    amplitudine_treapta * 100;

% Valoarea finala a sistemului discret.

valoare_finala_discreta = ...
    dcgain(Hvd);

% Eroarea stationara pentru sistemul discret.

eroare_stationara_discreta = ...
    abs(amplitudine_treapta - ...
        valoare_finala_discreta);

fprintf('\n====================================================\n');
fprintf('        VALOARE FINALA SI EROARE STATIONARA\n');
fprintf('====================================================\n');

fprintf('Valoare finala continua: %.6f\n', ...
    valoare_finala);

fprintf('Eroare stationara continua: %.6f\n', ...
    eroare_stationara);

fprintf('Eroare stationara continua: %.3f %%\n', ...
    eroare_stationara_procente);

fprintf('Valoare finala discreta: %.6f\n', ...
    valoare_finala_discreta);

fprintf('Eroare stationara discreta: %.6f\n', ...
    eroare_stationara_discreta);

%% ================================================================
% 23. INDICATORII DE PERFORMANTA
% ================================================================

fprintf('\n====================================================\n');
fprintf('          INDICATORI SISTEM CONTINUU\n');
fprintf('====================================================\n');

fprintf('Timp de crestere: %.3f s\n', ...
    info_cont.RiseTime);

fprintf('Suprareglaj: %.2f %%\n', ...
    info_cont.Overshoot);

fprintf('Timp de stabilizare: %.3f s\n', ...
    info_cont.SettlingTime);

fprintf('Valoare de varf: %.6f\n', ...
    info_cont.Peak);

fprintf('Momentul valorii de varf: %.3f s\n', ...
    info_cont.PeakTime);

fprintf('\n====================================================\n');
fprintf('          INDICATORI SISTEM DISCRET\n');
fprintf('====================================================\n');

fprintf('Timp de crestere: %.3f s\n', ...
    info_disc.RiseTime);

fprintf('Suprareglaj: %.2f %%\n', ...
    info_disc.Overshoot);

fprintf('Timp de stabilizare: %.3f s\n', ...
    info_disc.SettlingTime);

fprintf('Valoare de varf: %.6f\n', ...
    info_disc.Peak);

fprintf('Momentul valorii de varf: %.3f s\n', ...
    info_disc.PeakTime);

%% ================================================================
% 24. TABEL COMPARATIV CONTINUU-DISCRET
% ================================================================

% Se creeaza un tabel cu principalii indicatori.

Indicator = {
    'Timp de crestere [s]';
    'Suprareglaj [%]';
    'Timp de stabilizare [s]';
    'Valoare de varf';
    'Momentul varfului [s]';
    'Valoare finala';
    'Eroare stationara'
    };

Continuu = [
    info_cont.RiseTime;
    info_cont.Overshoot;
    info_cont.SettlingTime;
    info_cont.Peak;
    info_cont.PeakTime;
    valoare_finala;
    eroare_stationara
    ];

Discret = [
    info_disc.RiseTime;
    info_disc.Overshoot;
    info_disc.SettlingTime;
    info_disc.Peak;
    info_disc.PeakTime;
    valoare_finala_discreta;
    eroare_stationara_discreta
    ];

Tabel_performanta = ...
    table(Indicator, Continuu, Discret);

fprintf('\n====================================================\n');
fprintf('             TABEL COMPARATIV\n');
fprintf('====================================================\n');

disp(Tabel_performanta);

%% ================================================================
% 25. DIAGRAMA BODE
% ================================================================

% Diagrama Bode permite analiza comportarii sistemului in domeniul
% frecventei.

figure('Name', 'Diagrama Bode');

margin(Hv);

grid on;

title('Diagrama Bode - sistem in bucla inchisa');

%% ================================================================
% 26. MARGINILE DE STABILITATE
% ================================================================

% Se determina:
%   Gm  - marginea de amplitudine;
%   Pm  - marginea de faza;
%   Wcg - frecventa asociata marginii de amplitudine;
%   Wcp - frecventa asociata marginii de faza.

[Gm, Pm, Wcg, Wcp] = margin(Hv);

fprintf('\n====================================================\n');
fprintf('             MARGINILE DE STABILITATE\n');
fprintf('====================================================\n');

fprintf('Marginea de amplitudine Gm: %.6f\n', ...
    Gm);

fprintf('Marginea de faza Pm: %.6f grade\n', ...
    Pm);

fprintf('Frecventa Wcg: %.6f rad/s\n', ...
    Wcg);

fprintf('Frecventa Wcp: %.6f rad/s\n', ...
    Wcp);

% Interpretarea marginii de faza.

if Pm > 0

    disp('Marginea de faza este pozitiva.');

else

    disp('Marginea de faza este negativa sau nula.');

end

% Interpretarea marginii de amplitudine.

if isfinite(Gm) && Gm > 1

    disp('Marginea de amplitudine indica o rezerva de stabilitate.');

else

    disp('Marginea de amplitudine necesita analiza suplimentara.');

end

%% ================================================================
% 27. INFLUENTA PERIOADEI DE ESANTIONARE
% ================================================================

% Se analizeaza trei valori ale perioadei de esantionare.

Ts1 = 0.05;
Ts2 = 0.10;
Ts3 = 0.20;

% Discretizarea prin metoda Tustin.

Hvd1 = c2d(Hv, Ts1, 'tustin');

Hvd2 = c2d(Hv, Ts2, 'tustin');

Hvd3 = c2d(Hv, Ts3, 'tustin');

% Vectorii de timp.

t1 = (0:Ts1:Tfinal)';

t2 = (0:Ts2:Tfinal)';

t3 = (0:Ts3:Tfinal)';

% Raspunsurile continue pentru aceleasi momente de timp.

y_cont1 = squeeze(step(Hv, t1));

y_cont2 = squeeze(step(Hv, t2));

y_cont3 = squeeze(step(Hv, t3));

% Raspunsurile discrete.

y_disc1 = squeeze(step(Hvd1, t1));

y_disc2 = squeeze(step(Hvd2, t2));

y_disc3 = squeeze(step(Hvd3, t3));

% Calcularea erorilor RMS.

eroare_RMS_Ts1 = ...
    sqrt(mean((y_cont1 - y_disc1).^2));

eroare_RMS_Ts2 = ...
    sqrt(mean((y_cont2 - y_disc2).^2));

eroare_RMS_Ts3 = ...
    sqrt(mean((y_cont3 - y_disc3).^2));

fprintf('\n====================================================\n');
fprintf('       INFLUENTA PERIOADEI DE ESANTIONARE\n');
fprintf('====================================================\n');

fprintf('Ts = %.2f s -> Eroare RMS = %.6f\n', ...
    Ts1, eroare_RMS_Ts1);

fprintf('Ts = %.2f s -> Eroare RMS = %.6f\n', ...
    Ts2, eroare_RMS_Ts2);

fprintf('Ts = %.2f s -> Eroare RMS = %.6f\n', ...
    Ts3, eroare_RMS_Ts3);

%% ================================================================
% 28. GRAFICUL ERORII RMS IN FUNCTIE DE Ts
% ================================================================

Ts_valori = [
    Ts1;
    Ts2;
    Ts3
    ];

erori_RMS = [
    eroare_RMS_Ts1;
    eroare_RMS_Ts2;
    eroare_RMS_Ts3
    ];

figure('Name', 'Influenta perioadei de esantionare');

plot(Ts_valori, ...
     erori_RMS, ...
     'o-', ...
     'LineWidth', 1.4);

grid on;

xlabel('Perioada de esantionare Ts [s]');
ylabel('Eroare RMS');

title('Influenta perioadei de esantionare asupra erorii Tustin');

%% ================================================================
% 29. COMPARATIA RASPUNSURILOR PENTRU DIFERITE Ts
% ================================================================

figure('Name', 'Comparatia diferitelor Ts');

plot(t, y_cont, ...
    'LineWidth', 1.5);

hold on;

stairs(t1, y_disc1, ...
    'LineWidth', 1.0);

stairs(t2, y_disc2, ...
    'LineWidth', 1.0);

stairs(t3, y_disc3, ...
    'LineWidth', 1.0);

yline(amplitudine_treapta, '--', ...
    'Referinta');

grid on;

xlabel('Timp [s]');
ylabel('Amplitudine');

title('Influenta perioadei de esantionare asupra raspunsului');

legend('Continuu', ...
       'Tustin - Ts = 0.05 s', ...
       'Tustin - Ts = 0.10 s', ...
       'Tustin - Ts = 0.20 s', ...
       'Referinta', ...
       'Location', 'best');

hold off;

%% ================================================================
% 30. PERIOADA DE ESANTIONARE RECOMANDATA
% ================================================================

% Regula orientativa:
%
%          tau
% Ts = -----------
%           10
%
% unde tau este constanta de timp dominanta.

Ts_recomandat = ...
    constanta_timp_dominanta / 10;

fprintf('\n====================================================\n');
fprintf('       PERIOADA DE ESANTIONARE RECOMANDATA\n');
fprintf('====================================================\n');

fprintf('Constanta de timp dominanta: %.6f s\n', ...
    constanta_timp_dominanta);

fprintf('Perioada de esantionare recomandata: %.6f s\n', ...
    Ts_recomandat);

%% ================================================================
% 31. EVALUAREA AUTOMATA A DISCRETIZARII
% ================================================================

fprintf('\n====================================================\n');
fprintf('           EVALUAREA DISCRETIZARII\n');
fprintf('====================================================\n');

if eroare_RMS < 0.01

    fprintf(['Pentru Ts = %.2f s, discretizarea Tustin ' ...
             'ofera o aproximare foarte buna.\n'], Ts);

elseif eroare_RMS < 0.05

    fprintf(['Pentru Ts = %.2f s, discretizarea Tustin ' ...
             'ofera o aproximare buna.\n'], Ts);

else

    fprintf(['Pentru Ts = %.2f s, exista diferente ' ...
             'semnificative intre sistemul continuu si cel discret.\n'], Ts);

end

% Compararea erorilor obtinute pentru diferite Ts.

if eroare_RMS_Ts1 < eroare_RMS_Ts2 && ...
   eroare_RMS_Ts2 < eroare_RMS_Ts3

    fprintf(['Reducerea perioadei de esantionare imbunatateste ' ...
             'aproximarea sistemului continuu.\n']);

else

    fprintf(['Pentru valorile analizate, eroarea nu este strict ' ...
             'descrescatoare.\n']);

end

%% ================================================================
% 32. VERIFICAREA TIMPULUI DE SIMULARE
% ================================================================

% Se verifica daca timpul de simulare este suficient de mare
% fata de timpul de stabilizare al sistemului.

if Tfinal >= 5 * info_cont.SettlingTime

    disp('Timpul de simulare este suficient pentru analiza.');

else

    disp('Se recomanda cresterea timpului de simulare.');

end

%% ================================================================
% 33. TIMPUL DE STABILIZARE TEORETIC
% ================================================================

% Pentru un pol dominant real se poate utiliza aproximarea:
%
%        Ts aproximativ = 4 / |Re(p_dominant)|

Ts_teoretic = ...
    4 / abs(real(pol_dominant));

fprintf('\n====================================================\n');
fprintf('             TIMP DE STABILIZARE\n');
fprintf('====================================================\n');

fprintf('Timp de stabilizare teoretic: %.3f s\n', ...
    Ts_teoretic);

fprintf('Timp de stabilizare MATLAB: %.3f s\n', ...
    info_cont.SettlingTime);

%% ================================================================
% 34. CONCLUZII AUTOMATE
% ================================================================

fprintf('\n====================================================\n');
fprintf('                 CONCLUZII FINALE\n');
fprintf('====================================================\n');

% Stabilitatea sistemului continuu.

if isstable(Hv)

    fprintf('1. Sistemul continuu in bucla inchisa este STABIL.\n');

else

    fprintf('1. Sistemul continuu in bucla inchisa este INSTABIL.\n');

end

% Stabilitatea sistemului discret.

if isstable(Hvd)

    fprintf('2. Sistemul discret obtinut prin Tustin este STABIL.\n');

else

    fprintf('2. Sistemul discret obtinut prin Tustin este INSTABIL.\n');

end

% Eroarea stationara.

if eroare_stationara < 0.01

    fprintf(['3. Eroarea stationara este foarte mica ' ...
             '(sub 1%% din referinta).\n']);

elseif eroare_stationara < 0.05

    fprintf(['3. Eroarea stationara este redusa ' ...
             '(sub 5%% din referinta).\n']);

else

    fprintf(['3. Eroarea stationara este semnificativa ' ...
             'si trebuie analizata.\n']);

end

% Precizia discretizarii.

if eroare_RMS < 0.01

    fprintf(['4. Discretizarea Tustin este foarte precisa ' ...
             'pentru Ts utilizat.\n']);

elseif eroare_RMS < 0.05

    fprintf(['4. Discretizarea Tustin ofera o aproximare buna.\n']);

else

    fprintf(['4. Diferenta dintre sistemul continuu si discret ' ...
             'este semnificativa.\n']);

end

% Perioada de esantionare.

fprintf(['5. Perioada de esantionare utilizata este %.3f s.\n'], ...
    Ts);

fprintf(['   Perioada recomandata orientativ este %.6f s.\n'], ...
    Ts_recomandat);

% Indicatorii principali.

fprintf(['6. Sistemul continuu are un timp de crestere de %.3f s, ' ...
         'un suprareglaj de %.2f %% si un timp de stabilizare ' ...
         'de %.3f s.\n'], ...
         info_cont.RiseTime, ...
         info_cont.Overshoot, ...
         info_cont.SettlingTime);

% Diferenta continuu-discret.

fprintf(['7. Eroarea absoluta maxima dintre sistemul continuu ' ...
         'si cel discret este %.6f.\n'], ...
         eroare_absoluta_maxima);

fprintf(['8. Eroarea RMS dintre sistemul continuu si cel discret ' ...
         'este %.6f.\n'], ...
         eroare_RMS);

% Indicatorii IAE si ISE.

fprintf(['9. Indicatorii integrali ai erorii sunt: ' ...
         'IAE = %.6f si ISE = %.6f.\n'], ...
         IAE, ISE);

% Marginile de stabilitate.

fprintf(['10. Marginea de faza este %.3f grade.\n'], ...
    Pm);

fprintf(['    Marginea de amplitudine este %.3f.\n'], ...
    Gm);

fprintf('\n====================================================\n');
fprintf('              SFARSITUL ANALIZEI\n');
fprintf('====================================================\n');