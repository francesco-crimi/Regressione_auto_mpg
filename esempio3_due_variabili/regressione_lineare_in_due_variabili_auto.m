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
y_raw = data{:, 3};  %usa la terza colonna (o la settima colonna)
z = data{:, 1};      %usa la prima colonna
%Normalizzazione di x e y (perchè sono troppo grandi)
x = (x_raw - min(x_raw)) / (max(x_raw) - min(x_raw));
y = (y_raw - min(y_raw)) / (max(y_raw) - min(y_raw));
% Se le y sono l'anno di produzione e non la cilindrata allora non
% le normalizzo
% y = y_raw  ; 
figure;
%Plot dei punti reali
plot3(x, y, z, 'ro'); 
hold on
grid on
N = length(x);
X = [ones(N, 1) x(:) y(:)];
a = (X'*X)\X'*z; %Equivalente a pseudo-inversa di Moore-Penrose
hold on
%Creazione del piano di regressione per il grafico
[X_grid, Y_grid] = meshgrid(linspace(min(x), max(x), 30), linspace(min(y), max(y), 30));
%Disegno del piano
surf(X_grid, Y_grid, a(1) + a(2)*X_grid + a(3)*Y_grid ,'FaceColor', 'cyan', 'FaceAlpha', 0.5);
grid on
title('Regressione Lineare Y = (Consumo) , X = (Peso,Cilindrata) ')
% title('Regressione Lineare Y = (Consumo) , X = (Peso,Anno di produzione) ')
xlabel('peso (normalizzato)');
ylabel('cilindrata (normalizzata)');
% ylabel('anno di produzione');
zlabel('efficienza (km/l)') ;
mse_lin = mean((z- X * a).^2);
disp(mse_lin)

