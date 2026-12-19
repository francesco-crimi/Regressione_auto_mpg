clear all
close all
%Fissiamo il seme per rendere l'esperimento ripetibile, in quanto matlab
%ogni volta sceglie un metodo randomico per scegliere un numero a caso. 
% In tal caso verrà sempre un grado diverso. 
% Quindi conviene fissare tale metodo.
rng(0);
% Generazione di M punti basati su una funzione logaritmica + rumore
M = 100;
x = linspace(0.5, 50, M); 
%Modello reale sottostante: y = 5 * log(x) + 2
%Aggiungiamo un rumore che segue una distribuzione normale
%con media nulla e deviazione standard s
s = 1.8;
y = 5 * log(x) + 2 +s * randn(1, M);
%Uso il cross-validation per trovare il polinomio di grado ottimo
n_ripetizioni = 100; %Aumentato a 100 per massima stabilità
%Considero polinomi fino a grado 10 
max_grado = 10; 
%Per stabilire il grado migliore uso il Cross-Validation e calcolo MSE a
%ogni ripetizione e ne faccio la media.
%Infine prendo il grado con MSE medio più piccolo. 
mse_test_accumulato = zeros(1, max_grado);

%Loop per la media dell'MSE
for r = 1:n_ripetizioni
    idx = randperm(M); 
    n_train = round(M* 0.80);    %Uso l'80% dei dati per l'addestramento e il 20% come test
    xtr = x(idx(1:n_train));     %dati (x) che mantengo 
    ytr = y(idx(1:n_train));     %dati (y) che mantengo
    xte = x(idx(n_train+1:end)); %dati (x) che uso come test
    yte = y(idx(n_train+1:end)); %dati (y) che uso come test
    for k = 1:max_grado
        Xtr = ones(length(xtr), k+1);
        Xte = ones(length(xte), k+1);
        for p = 1:k
            Xtr(:, p+1) = xtr.^p; %con questa costruisco il polinomio di grado k
            Xte(:, p+1) = xte.^p; %con questa calcolo il polinomio nei dati test e calcolo la differenza con le y test per calcolare MSE
        end
        a = (Xtr'*Xtr)\Xtr'*ytr'; 
% è equivalente: a = inv(X'*X)*X'*y' (Pseudo-inversa di Moore-Penrose)
%il metodo utilizzato è migliore perchè invece che
%calcoalre esplicitamente l'inversa, matlab usa algoritmi di
%fattorizzazione che sono numericamente più stabili
        mse_test_accumulato(k) = mse_test_accumulato(k) + mean((yte' - Xte * a).^2); %calcolo MSE
    end
end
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
figure;
plot(x, y, 'o')
hold on
N = length(x);
X =ones(N,grado_ottimo+1);
for p = 1:grado_ottimo
    X(:, p+1) = x(:).^p; 
end
a = (X'*X)\X'*y'; 
% è equivalente: a = inv(X'*X)*X'*y' (Pseudo-inversa di Moore-Penrose)
hold on
plot(x, X * a, '-')
grid on
title(['Regressione Polinomiale con polinomio di grado ottimo: ' num2str(grado_ottimo)])
legend('Dati', ['Modello polinomiale con grado ' num2str(grado_ottimo)]);
legend(Location="northwest")
mse_pol = mean((y(:) - X * a).^2);
disp(mse_pol)