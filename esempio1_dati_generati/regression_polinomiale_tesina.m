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
y = 5 * log(x) + 2 + s * randn(1, M);
plot(x, y, 'o')
hold on
N = length(x);
%Ciclo sui gradi da 2 a 10
colori = {'red', 'green', 'blue', 'magenta', 'cyan', 'black', [1 0.5 0], [0.5 0 0.5], [0 0.5 0.5]}; % Colori diversi per ogni grado
for k=2:10
    X = zeros(N, k+1);
    for p = 0:k
        X(:, p+1) = x(:).^p; %costruisco il polinomio di grado k
    end
    a = (X'*X)\X'*y'; 
% è equivalente: a = inv(X'*X)*X'*y' (Pseudo-inversa di Moore-Penrose)
%il metodo utilizzato è semplicemente migliore perchè invece che
%calcolare esplicitamente l'inversa, matlab usa algoritmi di
%fattorizzazione che sono numericamente più stabili
    hold on
    plot(x, X * a, 'color' ,colori{k-1}, 'LineWidth', 1.5);
    grid on
end
title('Confronto Regressioni Polinomiali (Gradi 2-10)');
legend('Dati', 'Grado 2', 'Grado 3', 'Grado 4', 'Grado 5','Grado 6', 'Grado 7', 'Grado 8', 'Grado 9', 'grado 10');
legend(Location = 'Southeast');
