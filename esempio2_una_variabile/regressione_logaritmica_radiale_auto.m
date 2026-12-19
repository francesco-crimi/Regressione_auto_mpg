clear all
close all
%Fissiamo il seme per rendere l'esperimento ripetibile, in quanto matlab
%ogni volta sceglie un metodo randomico per scegliere un numero a caso. In
%tal caso verrà sempre un grado diverso. Quindi conviene fissare tale
%metodo.
rng(0);
%Caricamento dati
opts = detectImportOptions('auto-mpg.xlsx');
%Dico a MATLAB di trattare MPG e Peso come numeri, ignorando il testo
opts = setvaropts(opts, {opts.VariableNames{1}, opts.VariableNames{5}}, 'TreatAsMissing', '?');
data = readtable('auto-mpg.xlsx', opts);

%Seleziona le righe che mi interessano
data = data(1:end, :);

%Estraggo le variabili (X = Peso, Y = MPG)
x_raw = data{:, 5};  %usa la quinta colonna
y = data{:, 1};      %usa la prima colonna
%Normalizzazione di X (perchè sono troppo grandi)
x = (x_raw - min(x_raw)) / (max(x_raw) - min(x_raw));
M = length(x);
% Definiamo la base (radiale logaritmica)
% Usiamo eps (un numero piccolissimo) per evitare log(0)
epsilon=1;
phi = @(x, xm) log(abs(x - xm) + epsilon);

%Uso il Cross-Validation per trovare il numero di basi ottimo
n_basi_max = 20; %numero di basi ottimo
n_ripetizioni = 100;
%Per stabilire il numero di basi ottimo uso il Cross-Validation e calcolo 
%MSE a ogni ripetizione e ne faccio la media. Infine prendo il numero di 
%basi con MSE medio più piccolo.
mse_test_accumulato = zeros(1, n_basi_max);

%Loop per la media dell'MSE
for r = 1:n_ripetizioni
    idx = randperm(M);
    n_train = round(M * 0.80); %Uso l'80% dei dati per l'addestramento e il 20% come test
    xtr = x(idx(1:n_train)); %dati (x) che mantengo
    ytr = y(idx(1:n_train)); %dati (y) che mantengo
    xte = x(idx(n_train+1:end)); %dati (x) che uso come test
    yte = y(idx(n_train+1:end)); %dati (y) che uso come test
    for k = 1:n_basi_max
        Xtr = ones(length(xtr), k+1);
        Xte = ones(length(xte), k+1);
        % Distribuiamo k centri uniformemente tra il minimo e il massimo di x
        centri= linspace(min(x), max(x), k);
        for b = 1:k
            %Applichiamo la funzione phi invece della potenza del polinomio
            Xtr(:, b+1) = phi(xtr, centri(b)); %con questa costruisco la base che uso
            Xte(:, b+1) = phi(xte, centri(b)); %con questa calcolo la base 
            %nei dati test e calcolo la differenza con le y test per calcolare MSE
        end
        a = (Xtr' * Xtr) \ (Xtr' * ytr(:)); %Equivalente a pseudo-inversa di Moore-Penrose 
        mse_test_accumulato(k) = mse_test_accumulato(k) + mean((yte(:) - Xte * a).^2); %calcolo MSE
    end
end
% Media degli errori
mse_test_medio = mse_test_accumulato / n_ripetizioni;
%Plottiamo MSE in funzione del numero di basi
figure;
plot(1:n_basi_max, mse_test_medio, '-s', 'LineWidth', 2, 'MarkerFaceColor', 'r');
grid on;
xlabel('Numero di basi (k)');
ylabel('MSE Medio');
title('Andamento MSE in funzione del numero di basi usando C-V (80-20)');
[~, k_ottimo] = min(mse_test_medio);
% valore_min sarà l'MSE più basso, k_ottimo sarà il numero di basi
[valore_min, k_ottimo] = min(mse_test_medio);

fprintf('------------------------------------\n');
fprintf('Il numero di basi OTTIMO è: %d\n', k_ottimo);
fprintf('L''MSE corrispondente è: %.4f\n', valore_min);
fprintf('------------------------------------\n');
%Plotto la base ottima
centri=linspace(min(x), max(x), k_ottimo);
X=ones(M, k_ottimo + 1);
for b = 1:k_ottimo
    X(:, b+1)=phi(x, centri(b));
end
a = (X'*X)\X'*y; %Equivalente a pseudo-inversa di Moore-Penrose 
hold on
%ho il problema che i dati non sono ordinati, quindi uso delle x diverse
x_disegno = linspace(min(x), max(x), 200)'; 
%Costruiamo la matrice X per questi 200 punti
X_disegno = ones(200, k_ottimo + 1);
for b = 1:k_ottimo
    X_disegno(:, b+1) = phi(x_disegno, centri(b));
end
hold on
figure
plot(x, y, 'o')
hold on
plot(x_disegno, X_disegno * a, '-')
title(['Regressione con Basi Logaritmiche Radiali (K = ', num2str(k_ottimo), ')'])
grid on
legend('Dati', 'Modello Logaritmico radiale')
xlabel('peso (normalizzato)');
ylabel('efficienza (km/l)');
mse_log = mean((y(:) - X * a).^2);
disp(mse_log)
