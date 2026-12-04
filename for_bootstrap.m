%% Created by Anne Bremmer, Student Technical Medicine University of Twente, 6-11-2025
% Uses bootstrap to calculate the weighted mean difference in F1-score between
% SleepRT and LS detector and to calculate the weighted mean F1-score for
% each method.

clear all;
close all;

%load data
Scores = readtable("LS_bandpass.xlsx", 'Sheet', 'ESES_scores');
SleepRTdata = readtable("SleepRT_scores", 'Sheet', 'ESES');
%Retrieves F1-scores out of Excel files
ESES = Scores.F1score_ESES;
Original = Scores.F1score_Orig;
SleepRT = SleepRTdata.Var5;


%weight is FN+TP (GS score, stays consistent for all methods)
weight = Scores.Gewicht;
valid_idx = (weight >0);
eses_valid = ESES(valid_idx);
orig_valid = Original(valid_idx);
sleeprt_valid = SleepRT(valid_idx);
weights_valid = weight(valid_idx);



%% Bootstrap-for-loop to calculate the weighted mean difference of F1-score between SleepRT and LS detector. Also displays 95% CI and empirical P-value

%difference for each pair of F1-scores (per EEG)
diff = orig_valid - sleeprt_valid;
%bootstrap replications 
R = 10000;
n = numel(diff);

boot_mean_weight = zeros(R,1);

%ensures that randomisation is reproducible
rng('default');

for i = 1:R
    %random indices
    idx = randi(n,n,1);
    %couples difference to associated weight
    diff_samp = diff(idx);
    weight_samp = weights_valid(idx);
    %paired bootstrap for weighted mean difference:
    boot_mean_weight(i) = sum(diff_samp.*weight_samp)/sum(weight_samp);
end

% Mean for all bootstraps replications, approaches obs_mean
boot_mean = mean(boot_mean_weight);

%95 CI for weighted mean difference F1-score
CI = prctile(boot_mean_weight, [2.5 97.5]);

% The "real" weighted mean difference of dataset with F1-scores (no bootstrap)
obs_mean = sum(diff.*weights_valid) / sum(weights_valid);

% empirical P-value
emp_p = mean(abs(boot_mean_weight) >= abs(obs_mean));


fprintf('Weighted Paired mean bootstrap (tussen Original en SleepRT (DEESWAS patiënten)):\n');
fprintf('Observed mean diff = %.4f\n', obs_mean);
fprintf('bootstrap mean diff = %.4f\n', boot_mean);
fprintf('95%% CI bootstrap diff = [%.4f, %.4f]\n', CI(1), CI(2));
fprintf('Empirical p-value = %.4f\n', emp_p);


%% Bootstrap-for-loop voor gewogen gemiddelde F1-score van ESES methode (incl 95% CI en std voor spreiding)
% Aangezien de ORIGINAL parameter set is gekozen staat deze bootstrap-for
% loop uit. Mogelijk kan die voor toekomstig gebruik nuttig zijn.

% boot_mean_weight_eses = zeros(R,1);
% 
% for i = 1:R
%     %random indices nemen
%     idx = randi(n,n,1);
%     %koppelt het verschil en gewicht aan elkaar
%     eses_samp = eses_valid(idx);
%     weight_samp = weights_valid(idx);
%     %paired bootstrap op gewogen gemiddelde:
%     boot_mean_weight_eses(i) = sum(eses_samp.*weight_samp)/sum(weight_samp);
% end
% 
% %gemiddelde van alle bootstrap schattingen --> benadert obs_mean
% boot_mean_eses = mean(boot_mean_weight_eses);
% 
% 
% %95 procent interval van gemiddelde F1-score van bootstrap
% CI_eses = prctile(boot_mean_weight_eses, [2.5 97.5]);
% 
% %Het "echte" gemiddelde van de 18 F1-scores
% obs_mean_eses = sum(eses_valid.*weights_valid) / sum(weights_valid);
% 
% %standaard deviatie van gewogen gemiddelde F1-score (niet bootstrap, zegt
% %wat over de spreiding van de F1-scores en de stabiliteit van je methode)
% std_mean_eses = sqrt(sum(weights_valid .* (eses_valid - obs_mean_eses).^2) / sum(weights_valid));
% 
% % Resultaten
% fprintf('Bootstrap op ESES:\n');
% fprintf('Werkelijk gewogen gemiddelde F1-Score ESES = %.4f\n', obs_mean_eses);
% fprintf('bootstrap benadering gewogen gemiddelde F1-score ESES = %.4f\n', boot_mean_eses);
% fprintf('95%% CI bootstrap ESES = [%.4f, %.4f]\n', CI_eses(1), CI_eses(2));
% fprintf('spreiding F1-score ESES = %.4f\n', std_mean_eses);

%% Bootstrap-for-loop for weighted mean F1-score for Original parameter file LS detector (with 95% CI and standard deviation)
boot_mean_weight_orig = zeros(R,1);

for i = 1:R
    %random indices
    idx = randi(n,n,1);
    %couples f1-score to associated weight
    orig_samp = orig_valid(idx);
    weight_samp = weights_valid(idx);
    %paired bootstrap for weighted mean:
    boot_mean_weight_orig(i) = sum(orig_samp.*weight_samp)/sum(weight_samp);
end

% Mean for all bootstraps replications, approaches obs_mean
boot_mean_orig = mean(boot_mean_weight_orig);

%95% CI
CI_orig = prctile(boot_mean_weight_orig, [2.5 97.5]);

% The "real" weighted mean of F1-scores (no bootstrap)
obs_mean_orig = sum(orig_valid.*weights_valid) / sum(weights_valid);

%standard deviation weighted mean F1-scores. (Tells more about the
%stability of the method, no bootstrap)
std_mean_orig = sqrt(sum(weights_valid .* (orig_valid - obs_mean_orig).^2) / sum(weights_valid));

% Results
fprintf('Bootstrap op F1-score Original:\n');
fprintf('Werkelijk gewogen gemiddelde F1-Score Original = %.4f\n', obs_mean_orig);
fprintf('bootstrap benadering gewogen gemiddelde F1-score Original = %.4f\n', boot_mean_orig);
fprintf('95%% CI bootstrap Original = [%.4f, %.4f]\n', CI_orig(1), CI_orig(2));
fprintf('spreiding F1-score Original = %.4f\n', std_mean_orig);

%% Bootstrap-for-loop for weighted mean F1-score for SleepRT (with 95% CI and standard deviation)
boot_mean_weight_sleeprt = zeros(R,1);

for i = 1:R
    %random indices
    idx = randi(n,n,1);
    %couples f1-score to associated weight
    sleeprt_samp = sleeprt_valid(idx);
    weight_samp = weights_valid(idx);
    %paired bootstrap for weighted mean:
    boot_mean_weight_sleeprt(i) = sum(sleeprt_samp.*weight_samp)/sum(weight_samp);
end

% Mean for all bootstraps replications, approaches obs_mean
boot_mean_sleeprt = mean(boot_mean_weight_sleeprt);


%95% CI
CI_sleeprt = prctile(boot_mean_weight_sleeprt, [2.5 97.5]);

% The "real" weighted mean of F1-scores (no bootstrap)
obs_mean_sleeprt = sum(sleeprt_valid.*weights_valid) / sum(weights_valid);

%standard deviation weighted mean F1-scores. (Tells more about the
%stability of the method, no bootstrap)
std_mean_sleeprt = sqrt(sum(weights_valid .* (sleeprt_valid - obs_mean_sleeprt).^2) / sum(weights_valid));

% Results
fprintf('Bootstrap op SleepRT:\n');
fprintf('Werkelijk gewogen gemiddelde F1-Score SleepRT = %.4f\n', obs_mean_sleeprt);
fprintf('bootstrap benadering gewogen gemiddelde F1-score SleepRT = %.4f\n', boot_mean_sleeprt);
fprintf('95%% CI bootstrap SleepRT = [%.4f, %.4f]\n', CI_sleeprt(1), CI_sleeprt(2));
fprintf('spreiding F1-score SleepRT = %.4f\n', std_mean_sleeprt);