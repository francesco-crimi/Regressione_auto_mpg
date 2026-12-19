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
%Ciclo sui gradi da 2 a 10
colori = {'red', 'green', 'blue', 'magenta', 'cyan', 'black', [1 0.5 0], [0.5 0 0.5], [0 0.5 0.5]}; % Colori diversi per ogni grado
%Creiamo un asse X ordinato per il disegno perchè i dati non sono in ordine
x_disegno = linspace(min(x), max(x), 200)';
for k=2:10
    X = ones(N, k+1);
    for p = 1:k
        X(:, p+1) = x(:).^p; %costruisco il polinomio di grado k
    end
    a =  (X'*X)\X'*y; %Equivalente a pseudo-inversa di Moore-Penrose
    X_disegno = ones(200, k+1);
    for p = 1:k
        X_disegno(:, p+1) = x_disegno.^p;
    end
    hold on
    plot(x_disegno, X_disegno * a, 'color' ,colori{k-1}, 'LineWidth', 1.5);
    grid on
end
title('Confronto Regressioni Polinomiali (Gradi 2-10)');
legend('Dati', 'Grado 2', 'Grado 3', 'Grado 4', 'Grado 5','Grado 6', 'Grado 7', 'Grado 8', 'Grado 9', 'grado 10');
xlabel('peso (normalizzato)');
ylabel('efficienza (km/l)');