clear all
close all
%Caricamento dati
opts = detectImportOptions('auto-mpg.xlsx');
%Dico a MATLAB di trattare MPG e Peso e  Cilindrata (o Anno di produzione) come numeri, ignorando il testo
opts = setvaropts(opts, {opts.VariableNames{1}, opts.VariableNames{3}, opts.VariableNames{5}, opts.VariableNames{7}}, 'TreatAsMissing', '?');
data = readtable('auto-mpg.xlsx', opts);

%Seleziona le righe che mi interessano
data = data(1:end, :);

%Estraggo le variabili (X = Peso, Y = MPG)
x_raw = data{:, 5};  %usa la quinta colonna
y_raw = data{:, 7};  %usa la terza o settima colonna
z = data{:, 1};      %usa la prima colonna
%Normalizzazione di x e y (perchè sono troppo grandi)
x = (x_raw - min(x_raw)) / (max(x_raw) - min(x_raw));
% y = (y_raw - min(y_raw)) / (max(y_raw) - min(y_raw));
% Se le y sono gli anni di produzione non normalizzo
y = y_raw ;
figure;
%Plot dei punti reali
plot3(x, y, z, 'ro'); 
hold on
grid on
N = length(x);
%Fissiamo il seme per rendere l'esperimento ripetibile, in quanto matlab
%ogni volta sceglie un metodo randomico per scegliere un numero a caso. In
%tal caso verrà sempre un grado diverso. Quindi conviene fissare tale
%metodo.
rng(0);
%Uso il cross-validation per trovare il polinomio di grado ottimo
n_ripetizioni = 100; %Aumentato a 100 per massima stabilità
%Considero polinomi fino a grado 5
max_grado = 18; 
%Per stabilire il grado migliore uso il Cross-Validation e calcolo MSE a
%ogni ripetizione e ne faccio la media. Infine prendo il grado con MSE medio più piccolo. 
mse_test_accumulato = zeros(1, max_grado);
% Creiamo una griglia 2D ordinata per il disegno
[X_grid, Y_grid] = meshgrid(linspace(min(x), max(x), 30), linspace(min(y), max(y), 30));
%Loop per la media dell'MSE
for r = 1:n_ripetizioni
    idx = randperm(N); 
    n_train = round(N* 0.80);    %Uso l'80% dei dati per l'addestramento e il 20% come test
    xtr = x(idx(1:n_train));     %dati (x) che mantengo 
    ytr = y(idx(1:n_train));     %dati (y) che mantengo
    ztr = z(idx(1:n_train));     %dati (z) che mantengo
    xte = x(idx(n_train+1:end)); %dati (x) che uso come test
    yte = y(idx(n_train+1:end)); %dati (y) che uso come test
    zte = z(idx(n_train+1:end)); %dati (z) che mantengo
    for k = 1:max_grado
        Xtr = ones(length(xtr), 1); %Qui inizializzo la matrice dei dati che tengo
        %con la prima colonna 
        Xte = ones(length(xte), 1); %Qui inizializzo la matrice dei dati test
        %con la prima colonna
        for p = 1:k
            Xtr = [Xtr, xtr.^p, ytr.^p] ; %con questa costruisco il polinomio di grado k
            Xte = [Xte, xte.^p, yte.^p]; %con questa calcolo il polinomio nei dati test e calcolo la differenza con le y test per calcolare MSE
        end
        a = (Xtr'*Xtr)\(Xtr'*ztr); %Equivalente a pseudo-inversa di Moore-Penrose
        mse_test_accumulato(k) = mse_test_accumulato(k) + mean((zte - Xte * a).^2); %calcolo MSE
    end
end
% Calcolo medie e scelta del grado vincitore
%Media degli errori
mse_test_medio = mse_test_accumulato / n_ripetizioni;
%Plottiamo MSE in funzione del grado
figure;
plot(1:max_grado, mse_test_medio, '-s', 'LineWidth', 2, 'MarkerFaceColor', 'r');
grid on;
xlabel('Grado del polinomio (k)');
ylabel('MSE Medio');
title('Andamento MSE in funzione del grado usando C-V (80-20)');
%Risultato
[valore_min, grado_ottimo] = min(mse_test_medio);
fprintf('Tabella Errori Medi (MSE Test):\n');
for k = 1:max_grado
    fprintf('Grado %2d: %.4f\n', k, mse_test_medio(k));
end
fprintf('------------------------------------\n');
fprintf('Il grado ottimo è: %d\n', grado_ottimo);
%plottiamo il grafico del polinomio di grado ottimo calcolandolo usando
%tutti i dati
hold on
% Ricalcolo X su tutti i dati per il grado ottimo
X =ones(N,1); % Inizio con una sola colonna di 1
for p = 1:grado_ottimo
    X = [X, x.^p, y.^p]; 
end
a = (X'*X)\(X'*z); %Equivalente a pseudo-inversa di Moore-Penrose
hold on
%ho il problema che i dati non sono ordinati, quindi uso delle x diverse
%Creazione della superficie per il grafico
Z_superficie = a(1) * ones(size(X_grid));
idx_a = 2;
for p = 1:grado_ottimo
    Z_superficie = Z_superficie + a(idx_a)*X_grid.^p + a(idx_a+1)*Y_grid.^p;
    idx_a = idx_a + 2;
end

% Aggiungo la superficie al primo grafico (Figura 1)
figure(1);
surf(X_grid, Y_grid, Z_superficie,'FaceColor', 'cyan', 'FaceAlpha', 0.5);
hold on
grid on
title(['Regressione polinomiale di grado ottimo: ' num2str(grado_ottimo) '.  Y = (Consumo), X = (Peso, Anno di produzione)'])
% title(['Regressione polinomiale di grado ottimo: ' num2str(grado_ottimo) '.  Y = (Consumo), X = (Peso, Cilindrata)'])
xlabel('peso (normalizzato)');
ylabel('anno di produzione')
% ylabel('cilindrata (normalizzata)') ;
zlabel('efficienza (km/l)');
mse_pol = mean((z- X * a).^2);
disp(mse_pol)