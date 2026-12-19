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
y = 5*log(x)+2+s*randn(1, M);
N = length(x);

% Definiamo la base (radiale logaritmica)
% Aggiungiamo epsilon un numero fissato per evitare log(0)
epsilon=1;
phi = @(x, xm) log(abs(x - xm) + epsilon);

%Uso il Cross-Validation per trovare il numero di basi ottimo
n_basi_max = 10; %numero di basi ottimo
n_ripetizioni = 100;
%Per stabilire il numero di basi ottimo uso il Cross-Validation e calcolo 
%MSE a ogni ripetizione e ne faccio la media. Infine prendo il numero di 
%basi con MSE medio più piccolo.
mse_test_accumulato = zeros(1, n_basi_max);

%Loop per la media dell'MSE
for r = 1:n_ripetizioni
    idx = randperm(M);
    n_train = round(M * 0.80);   %Uso l'80% dei dati per l'addestramento e il 20% come test
    xtr = x(idx(1:n_train));     %dati (x) che mantengo
    ytr = y(idx(1:n_train));     %dati (y) che mantengo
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
        a = (Xtr' * Xtr) \ (Xtr' * ytr(:)); 
% è equivalente: a = inv(X'*X)*X'*y' (Pseudo-inversa di Moore-Penrose)
%il metodo utilizzato è semplicemente migliore perchè invece che
%calcoalre esplicitamente l'inversa, matlab usa algoritmi di
%fattorizzazione
%che sono numericamente più stabili
        mse_test_accumulato(k) = mse_test_accumulato(k) + mean((yte(:) - Xte * a).^2); %calcolo MSE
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
a = (X'*X)\X'*y(:); 
% è equivalente: a = inv(X'*X)*X'*y' (Pseudo-inversa di Moore-Penrose)
%il metodo utilizzato è semplicemente migliore perchè invece che
%calcoalre esplicitamente l'inversa, matlab usa algoritmi di
%fattorizzazione che sono numericamente più stabili
figure;
plot(x, y, 'o')
hold on
plot(x, X*a, 'r-', 'LineWidth', 2)
title(['Regressione con Basi Logaritmiche Radiali (K = ', num2str(k_ottimo), ')'])
grid on
legend('Dati', 'Modello Logaritmico radiale')
mse_log = mean((y(:) - X * a).^2);
disp(mse_log)