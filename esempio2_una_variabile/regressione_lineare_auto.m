clear all
close all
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
plot(x, y, 'o')
hold on
N = length(x);
X = [ones(N, 1) x(:)];
a = (X'*X)\X'*y; %Equivalente a pseudo-inversa di Moore-Penrose
hold on
plot(x, a(1)+a(2)*x, '-')
grid on
title('Regressione Lineare')
legend('Dati', 'Modello lineare');
xlabel('peso (normalizzato)');
ylabel('efficienza (km/l)');
mse_lin = mean((y(:) - X * a).^2);
disp(mse_lin);
%Determiniamo il coefficiente di correlazione di Pearson
x = x - mean(x);
y = y - mean(y);
%coefficiente di correlazione di Pearson
r = (x' * y) / sqrt((x' * x) * (y' * y));
fprintf('Correlazione: %.4f\n', r);