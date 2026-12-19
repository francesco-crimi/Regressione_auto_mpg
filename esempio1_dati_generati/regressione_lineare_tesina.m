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
X = [ones(N, 1) x(:)];
a = (X'*X)\X'*y';  
% è equivalente: a = inv(X'*X)*X'*y' (Pseudo-inversa di Moore-Penrose)
%il metodo utilizzato è semplicemente migliore perchè invece che
%calcoalre esplicitamente l'inversa, matlab usa algoritmi di
%fattorizzazione che sono numericamente più stabili
mse_lin = mean((y(:) - X * a).^2);
disp(mse_lin) ;
hold on
plot(x, a(1)+a(2)*x, '-')
grid on
title('Regressione Lineare')
legend('Dati', 'Modello lineare')
legend(Location="northwest")
%determiniamo il coefficiente di correlazione di Pearson
x = x - mean(x);
y = y - mean(y);
%coefficiente di correlazione di Pearson
r = (x * y') / sqrt((x * x') * (y * y'));
fprintf('Correlazione: %.4f\n', r);