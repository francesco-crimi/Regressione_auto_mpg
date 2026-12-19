clear all
close all
%Caricamento dati
opts = detectImportOptions('auto-mpg.xlsx');
%Dico a MATLAB di trattare MPG e Peso e Cilindrata (o anno di produzione) come numeri, ignorando il testo
opts = setvaropts(opts, {opts.VariableNames{1}, opts.VariableNames{3} , opts.VariableNames{5} ,opts.VariableNames{7}}, 'TreatAsMissing', '?');
data = readtable('auto-mpg.xlsx', opts);

%Seleziona le righe che mi interessano
data = data(1:end, :);

%Estraggo le variabili (X = Peso, Y = MPG)
x_raw = data{:, 5};  %usa la quinta colonna
y_raw = data{:, 7};  %usa la terza colonna (o la settima colonna)
z = data{:, 1};      %usa la prima colonna
%Normalizzazione di x e y (perchè sono troppo grandi)
x = (x_raw - min(x_raw)) / (max(x_raw) - min(x_raw));
% y = (y_raw - min(y_raw)) / (max(y_raw) - min(y_raw));
% Se le y sono l'anno di produzione e non la cilindrata allora non
% le normalizzo
y = y_raw  ; 
figure;
%Plot dei punti reali
plot3(x, y, z, 'ro','LineWidth', 1.1); 
hold on
grid on
N = length(x);
% Definiamo la base (radiale logaritmica)
% Usiamo eps (un numero piccolo) per evitare log(0)
epsilon=1;
phi = @(x, y, xm, ym) log(sqrt((x - xm).^2 + (y - ym).^2) + epsilon);
%Uso il Cross-Validation per trovare il numero di basi ottimo
n_basi_max = 90; %numero di basi ottimo
n_ripetizioni = 100;
%Per stabilire il numero di basi ottimo uso il Cross-Validation e calcolo 
%MSE a ogni ripetizione e ne faccio la media. Infine prendo il numero di 
%basi con MSE medio più piccolo.
mse_test_accumulato = zeros(1, n_basi_max);
%Fissiamo il seme per rendere l'esperimento ripetibile, in quanto matlab
%ogni volta sceglie un metodo randomico per scegliere un numero a caso. In
%tal caso verrà sempre un grado diverso. Quindi conviene fissare tale
%metodo.
rng(0);
% Creiamo una griglia 2D ordinata per il disegno
[X_grid, Y_grid] = meshgrid(linspace(min(x), max(x), 30), linspace(min(y), max(y), 30));
%Loop per la media dell'MSE
for r = 1:n_ripetizioni
    idx = randperm(N); 
    n_train = round(N* 0.80); %Uso l'80% dei dati per l'addestramento e il 20% come test
    xtr = x(idx(1:n_train)); %dati (x) che mantengo 
    ytr = y(idx(1:n_train)); %dati (y) che mantengo
    ztr = z(idx(1:n_train)); %dati (z) che mantengo
    xte = x(idx(n_train+1:end)); %dati (x) che uso come test
    yte = y(idx(n_train+1:end)); %dati (y) che uso come test
    zte = z(idx(n_train+1:end)); %dati (z) che mantengo
    for k = 1:n_basi_max
        Xtr = ones(length(xtr), 1);
        Xte = ones(length(xte), 1);
        % Distribuiamo k centri uniformemente tra il minimo e il massimo di x
        centri_x= linspace(min(x), max(x), k);
        centri_y= linspace(min(y), max(y), k);
        for b = 1:k
            %Applichiamo la funzione phi invece della potenza del polinomio
            Xtr= [Xtr, phi(xtr, ytr, centri_x(b), centri_y(b))]; %con questa costruisco la base che uso
            Xte = [Xte, phi(xte, yte, centri_x(b), centri_y(b))]; %con questa calcolo la base 
            %nei dati test e calcolo la differenza con le y test per calcolare MSE
        end
        a = (Xtr' * Xtr) \ (Xtr' * ztr); %Equivalente a pseudo-inversa di Moore-Penrose 
        mse_test_accumulato(k) = mse_test_accumulato(k) + mean((zte - Xte * a).^2); %calcolo MSE
    end
end
% Media degli errori
mse_test_medio = mse_test_accumulato / n_ripetizioni;
%Plottiamo MSE in funzione del grado
figure;
plot(1:n_basi_max, mse_test_medio, '-s', 'LineWidth', 2, 'MarkerFaceColor', 'r');
grid on;
xlabel('Numero di basi (k)');
ylabel('MSE Medio');
% ylim([0,12]);
title('Andamento MSE in funzione del numero di basi usando C-V (80-20)');
[~, k_ottimo] = min(mse_test_medio);
% valore_min sarà l'MSE più basso, k_ottimo sarà il numero di basi
[valore_min, k_ottimo] = min(mse_test_medio);

fprintf('------------------------------------\n');
fprintf('Il numero di basi OTTIMO è: %d\n', k_ottimo);
fprintf('L''MSE corrispondente è: %.4f\n', valore_min);
fprintf('------------------------------------\n');
%Plotto la base ottima
%Ricalcolo centri ottimi
centri_x = linspace(min(x), max(x), k_ottimo);
centri_y = linspace(min(y), max(y), k_ottimo);
X_disegno = ones(N, 1);
for b = 1:k_ottimo
    X_disegno = [X_disegno, phi(x, y, centri_x(b), centri_y(b))];
end
a= (X_disegno'*X_disegno)\(X_disegno'* z); %Equivalente a pseudo-inversa di Moore-Penrose

% Calcolo superficie per il plot
Z_disegno = a(1) * ones(size(X_grid));
for b = 1:k_ottimo
    Z_disegno = Z_disegno + a(b+1) * phi(X_grid, Y_grid, centri_x(b), centri_y(b));
end
% Aggiungo la superficie al primo grafico (Figura 1)
figure(1);
surf(X_grid, Y_grid, Z_disegno,'FaceColor', 'cyan', 'FaceAlpha', 0.5);
hold on
title(['Regressione con Basi Logaritmiche Radiali (K = ', num2str(k_ottimo), ')'])
grid on
xlabel('peso (normalizzato)');
% ylabel('cilindrata (normalizzata)');
ylabel('anno di produzione');
zlabel('efficienza (km/l)') ;
mse_log = mean((z- X_disegno * a).^2);
disp(mse_log)
