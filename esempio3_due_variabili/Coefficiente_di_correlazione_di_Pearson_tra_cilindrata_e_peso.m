clear all
close all
%Caricamento dati
opts = detectImportOptions('auto-mpg.xlsx');
%Dico a MATLAB di trattare MPG e Peso e Cilindrata (o anno di produzione) come numeri, ignorando il testo
opts = setvaropts(opts, {opts.VariableNames{1}, opts.VariableNames{3} , opts.VariableNames{5} ,opts.VariableNames{7}}, 'TreatAsMissing', '?');
data = readtable('auto-mpg.xlsx', opts);

%Seleziona le righe che mi interessano
data = data(1:end, :);
% Assumendo 'peso' ,'cilindrata' e 'anno di produzione' come vettori colonna
x = data{:, 5};
y = data{:, 3};
z = data{:, 7};
%normalizzo l'entrata
x = (x - min(x)) / (max(x) - min(x));
x = x - mean(x);
y = y - mean(y);
z = z - mean(z);
%coefficienti di correlazione di Pearson
r_cc = (x' * y) / sqrt((x' * x) * (y' * y));
r_ap = (x' * z) / sqrt((x' * x) * (z' * z));
fprintf('Correlazione peso - cilindrata: %.4f\n', r_cc);
figure(Name='Correlazione peso - cilindrata')
plot(x, y, 'o')
N = length(x);
X = [ones(N, 1) x(:)];
a = (X'*X)\X'*y;
hold on
plot(x, a(1)+a(2)*x, '-')
title('Correlazione peso - cilindrata')
xlabel('peso (normalizzato)');
ylabel('cilindrata');
fprintf('Correlazione peso - anno di produzione: %.4f\n', r_ap);
figure(Name='Correlazione peso - anno di produzione')
plot(x, z, 'o')
N = length(x);
X = [ones(N, 1) x(:)];
a = (X'*X)\X'*z;
hold on
plot(x, a(1)+a(2)*x, '-')
title('Correlazione peso - anno di produzione')
xlabel('peso (normalizzato)');
ylabel('anno di produzione');