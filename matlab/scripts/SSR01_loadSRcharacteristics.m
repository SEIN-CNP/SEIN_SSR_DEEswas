% this script can be used to select subjects and load excel-data with sleep
% spindle characteristics derived from SleepRT

clear
close all
clc

% add current path from folder which contains this script
rootPath = matlab.desktop.editor.getActiveFilename;
RepoPath = fileparts(rootPath);
matlabFolder = strfind(RepoPath,'matlab');
addpath(genpath(RepoPath(1:matlabFolder+6)));

% set other paths and get paths where data is collected and where
% derivatives will be saved
myDataPath = SSR_personalDataPath();

% housekeeping
clear matlabFolder RepoPath rootPath 

%% patient settings - load excel with subjects to be included

subSelect = readtable(fullfile(myDataPath.proj_dirinput,'patientlist_SSRdeeSWAS.xlsx'),'VariableNamingRule','preserve');

%% load excel with sleep spindle characteristics for each subject

dataBase = struct();

for nSubj = 1:size(subSelect,1)
    
    dataBase(nSubj).subj = subSelect.onderzoeksnummer{nSubj};
    dataBase(nSubj).sex = subSelect.geslacht{nSubj};
    dataBase(nSubj).age = subSelect.("leeftijd tijdens EEG")(nSubj);

    filename1 = fullfile(myDataPath.proj_dirinput,'patientexcel_SSRdeeSWAS.xlsx');
    sheetName1 = subSelect.onderzoeksnummer{nSubj};
    tmpCharacteristics = readtable(filename1, 'Sheet', sheetName1, 'VariableNamingRule','preserve');
    dataBase(nSubj).SRrate = tmpCharacteristics.SRrate;
    dataBase(nSubj).IQ = tmpCharacteristics.IQ;
    dataBase(nSubj).SWI = tmpCharacteristics.SWI;
    dataBase(nSubj).intensity = tmpCharacteristics.Intensity;
    
end

%% good luck with writing first analysis :)


% begin analyse
IQ=[dataBase.IQ];
karakteristieken = readtable(fullfile(myDataPath.proj_dirinput,'karakteristieken.xlsx'),'VariableNamingRule','preserve');
karakters = karakteristieken.Karakteristieken;
karakters(strcmp(karakters, 'IQ')) = [];
for i=1:length(karakters)
    naamkarakteristiek = karakters{i};
    waardes = [dataBase.(naamkarakteristiek)];
    [RHO, PVAL] = corr(waardes', IQ', 'Type', 'Spearman', 'Rows', 'complete');

    % Plot maken
    figure;
    scatter(waardes, IQ, 'filled');
    xlabel(naamkarakteristiek, 'Interpreter', 'none');
    ylabel('IQ');
    title(sprintf('Spearman correlatie met %s: R = %.4f, p = %.4f', naamkarakteristiek, RHO, PVAL));
    grid on;
end


%% dit was eerst deel van analyse, maar hierboven sneller
% 
% SWI=[dataBase.SWI];
% [RHO,PVAL]=corr(SWI',IQ','Type','Spearman');
% 
% figure;
% scatter(SWI, IQ, 'filled');
% xlabel('SWI');
% ylabel('IQ');
% title(sprintf('Spearman correlatie: R = %.4f, p = %.4f', RHO, PVAL));
% grid on;
% 
% 
% Intensity=[dataBase.intensity];
% [RHO1,PVAL1]=corr(Intensity',IQ','Type','Spearman');
% 
% figure;
% scatter(Intensity, IQ, 'filled');
% xlabel('Intensity');
% ylabel('IQ');
% title(sprintf('Spearman correlatie: R = %.4f, p = %.4f', RHO1, PVAL1));
% grid on;
% 
% SRrate=[dataBase.SRrate];
% [RHO2,PVAL2]=corr(SRrate',IQ','Type','Spearman');
% 
% figure;
% scatter(SRrate, IQ, 'filled');
% xlabel('SRrate');
% ylabel('IQ');
% title(sprintf('Spearman correlatie: R = %.4f, p = %.4f', RHO2, PVAL2));
% grid on;
% 
% %rho = SWI vs IQ
% %rho1 = intensity vs IQ
% %rho2 = SRrate vs IQ
% %rho3 = 


%% test test test !!






