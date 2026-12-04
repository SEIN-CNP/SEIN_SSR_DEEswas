%% Created by Anne Bremmer, Student Technical Medicine University of Twente, 6-11-2025
% Calculates F1-score for SleepRT compared to gold standard

clear all
close all

% load data
dataGS = readtable("Time_GS_Knfdb00040_08_03_21.xlsx"); % kolommen: Start, End
dataRT = readtable("spindle_time_SRT_Knfdb00040_08_03_21.xlsx"); % kolommen: Start, End

n1 = size(dataGS,1);
n2 = size(dataRT,1);

% Save results
overlapMatrix = zeros(n1,n2);
frac = zeros(n1,n2);


for i = 1:n1
    for j = 1:n2
        %select columns with data --> StartTime_s en EndTime_s
        s1 = dataGS{i,5}; e1 = dataGS{i,6};
        s2 = dataRT{j,3}; e2 = dataRT{j,4};

        % Calculates overlap
        overlap = max(0, min(e1,e2) - max(s1,s2));

        %calculates fraction of overlap for each sleep spindle
        dur1 = e1 - s1;
        dur2 = e2 - s2;

        if dur1 > 0
            frac(i,j) = overlap / ((dur1+dur2)-overlap);
        end
    end
end

%Highest overlap fraction in each row remains, all others become 0, to avoid multiple matches with one spindle:
[~, idxRowMax] = max(frac, [], 2); 
frac_rowbest = zeros(size(frac));
for i = 1:size(frac,1) 
    frac_rowbest(i, idxRowMax(i)) = frac(i, idxRowMax(i)); 
end

%Highest overlap fraction in each column remains, all others become 0, to avoid multiple matches with one spindle:
[~, idxColMax] = max(frac_rowbest, [], 1);  
frac_best = zeros(size(frac)); 
for j = 1:size(frac,2) 
    frac_best(idxColMax(j), j) = frac_rowbest(idxColMax(j), j); 
end

%threshold fraction of overlap: Above 20% overlap is TP
threshold = 0.2;

% Each column is a spindle detected by LS detector. Each match > 0.2 is a 
% True Positive (TP)
TP = frac_best > threshold;
num_TP = sum(TP(:));

% Each row is a spindle detected by the gold standard. If there is no
% overlap in a row (all values <= 0.2), this spindle was missed by the LS
% detector and counts as a False Negative (FN).
FN = all(frac_best <= threshold,2);
num_FN = sum(FN);

% Each column is a spindle detected by the LS detector. If there is no
% overlap in a row (all values <= 0.2), this spindle was does not excist in
% the gold standard and counts as a False Positive (FP).
FP = all(frac_best <= threshold,1);
num_FP = sum(FP);

%Calculation of statistical tests.
recall = num_TP/(num_TP+num_FN);
disp(["recall t.o.v. GS is: " recall]);
precision = num_TP/(num_TP+num_FP);
disp(["Precision t.o.v. GS is: " precision]);
F1 = 2*((precision*recall)/(precision+recall));
disp(["F1 score t.o.v. GS is: " F1]);

