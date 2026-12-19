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
y_raw = data{:, 3};  %usa la terza o la settima colonna
z = data{:, 1};      %usa la prima colonna
%Normalizzazione di x e y (perchè sono troppo grandi)
x = (x_raw - min(x_raw)) / (max(x_raw) - min(x_raw));
y = (y_raw - min(y_raw)) / (max(y_raw) - min(y_raw));
% Se le y sono gli anni di produzione non normalizziamo
% y = y_raw ;
figure;
%Plot dei punti reali
plot3(x, y, z, 'ko'); 
hold on
grid on
N = length(x);
%Ciclo sui gradi da 2 a 5
colori = {'red', 'green', 'blue', 'magenta', 'cyan'}; % Colori diversi per ogni grado
% Creiamo una griglia 2D ordinata per il disegno
[X_grid, Y_grid] = meshgrid(linspace(min(x), max(x), 30), linspace(min(y), max(y), 30));
for k=2:5
    X = ones(N, 1);
    for p = 1:k
        X= [X, x.^p, y.^p]; % Aggiunge potenze di x e y come variabili indipendenti
    end
    a = (X'*X)\(X'*z); %Equivalente a pseudo-inversa di Moore-Penrose
    % Calcoliamo il piano/superficie Z sulla griglia
    Z_disegno = a(1) * ones(size(X_grid));
    col_idx = 2;
    for p = 1:k
        Z_disegno = Z_disegno + a(col_idx)*X_grid.^p + a(col_idx+1)*Y_grid.^p;
        col_idx = col_idx + 2;
    end
    hold on
    surf(X_grid, Y_grid, Z_disegno, 'FaceAlpha', 0.2, 'EdgeColor', colori{k-1});
    grid on
end
% title('Confronto Regressioni Polinomiali (Gradi 2-5) Y = (Consumo) , X = (Peso , Anno di produzione) ');
title('Confronto Regressioni Polinomiali (Gradi 2-5) Y = (Consumo) , X = (Peso , Cilindrata) ');
xlabel('peso (normalizzato)');
% ylabel('anno di produzione');
ylabel('cilindrata (normalizzata)');
zlabel('efficienza (km/l)');
legend('Dati', 'Grado 2', 'Grado 3', 'Grado 4', 'Grado 5');