myDataPath = SSR_personalDataPath();

Algemeen = readtable(fullfile(myDataPath.proj_dirinput,'patientlist_SSRdeeSWAS.xlsx'), 'sheet', 'Algemeen','VariableNamingRule','preserve');
%% 

Leeftijd_tijdens_EEG = Algemeen.("leeftijd tijdens EEG");
SR_rate = Algemeen.SRrate;
SWI = Algemeen.SWI;
IQ = Algemeen.IQ;

[RHO,PVAL] = corr(Leeftijd_tijdens_EEG,IQ,'Type','Spearman');
[RHO1,PVAL1] = corr(SR_rate,IQ,'Type','Spearman');
[RHO2,PVAL2] = corr(SWI,IQ,'Type','Spearman');

figure;
scatter(Leeftijd_tijdens_EEG, IQ, 'filled');
xlabel('Leeftijd tijdens EEG');
ylabel('IQ');
title(sprintf('Spearman correlatie: R = %.3f, p = %.3f', RHO, PVAL));
grid on;

figure;
scatter(SR_rate, IQ, 'filled');
xlabel('SR Rate');
ylabel('IQ');
title(sprintf('Spearman correlatie: R = %.3f, p = %.3f', RHO1, PVAL1));
grid on;

figure;
scatter(SWI, IQ, 'filled');
xlabel('SWI');
ylabel('IQ');
title(sprintf('Spearman correlatie: R = %.3f, p = %.3f', RHO2, PVAL2));
grid on;
%% 

Frequenties = readtable(fullfile(myDataPath.proj_dirinput,'patientlist_SSRdeeSWAS.xlsx'), 'sheet', 'Frequenties (Hz)','VariableNamingRule','preserve');

Gemiddelde_frequentie = mean(Frequenties.knfDb00011);
FastSpindles = Frequenties.knfDb00011(Frequenties.knfDb00011 > 12);
aantal = numel(FastSpindles);

namen = {};              
gemiddelden = [];       

for i = 1:width(Frequenties)
    kolomNaam = Frequenties.Properties.VariableNames{i};
    kolomData = Frequenties.(kolomNaam);

    if isnumeric(kolomData)
        namen{end+1} = kolomNaam;
        gemiddelden(end+1) = mean(kolomData, 'omitnan');
    end
end

gemiddeldeTabel = table(gemiddelden', 'RowNames', namen, 'VariableNames', {'Gemiddelde'});

gem_frequenties = gemiddeldeTabel.Gemiddelde;
[RHOfr,PVALfr] = corr(gem_frequenties,IQ,'Type','Spearman');

figure;
scatter(gem_frequenties, IQ, 'filled');
xlabel('gem_frequenties');
ylabel('IQ');
title(sprintf('Spearman correlatie: R = %.3f, p = %.3f', RHOfr, PVALfr));
grid on;