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
karakteristieken = readtable(fullfile(myDataPath.proj_dirinput,'karakteristieken.xlsx'),'VariableNamingRule','preserve');
karakters = karakteristieken.Karakteristieken

for nSubj = 1:size(subSelect,1)
    
    dataBase(nSubj).subj = subSelect.onderzoeksnummer{nSubj};
    dataBase(nSubj).sex = subSelect.geslacht{nSubj};
    dataBase(nSubj).age = subSelect.("leeftijd tijdens EEG")(nSubj);

    filename1 = fullfile(myDataPath.proj_dirinput,'patientexcel_deeSWAS(dummy).xlsx');
    sheetName1 = subSelect.onderzoeksnummer{nSubj};
    tmpCharacteristics = readtable(filename1, 'Sheet', sheetName1, 'VariableNamingRule','preserve');
<<<<<<< Updated upstream
    dataBase(nSubj).SRrate = tmpCharacteristics.SRrate;
    dataBase(nSubj).IQ = tmpCharacteristics.IQ;
    dataBase(nSubj).SWI = tmpCharacteristics.SWI;
    dataBase(nSubj).intensity = tmpCharacteristics.Intensity;
    
=======
    for i=1:length(karakters)
        naamkarakteristiek1 = karakters{i};
        dataBase(nSubj).(naamkarakteristiek1) = tmpCharacteristics.(naamkarakteristiek1);
    end
>>>>>>> Stashed changes
end

%% good luck with writing first analysis :)


% begin analyse
<<<<<<< Updated upstream
IQ=[dataBase.IQ];
karakteristieken = readtable(fullfile(myDataPath.proj_dirinput,'karakteristieken.xlsx'),'VariableNamingRule','preserve');
karakters = karakteristieken.Karakteristieken;
karakters(strcmp(karakters, 'IQ')) = [];
=======
IQ_T1=[dataBase.IQ_T1];
karakters(strcmp(karakters, 'IQ_T1')) = [];
>>>>>>> Stashed changes
for i=1:length(karakters)
    naamkarakteristiek = karakters{i};
    waardes = [dataBase.(naamkarakteristiek)];
    [RHO, PVAL] = corr(waardes', IQ_T1', 'Type', 'Spearman', 'Rows', 'complete');

    % Plot maken
    figure;
    scatter(waardes, IQ_T1, 'filled');
    xlabel(naamkarakteristiek, 'Interpreter', 'none');
    ylabel('IQ_T1');
    title(sprintf('Spearman correlatie met %s: R = %.4f, p = %.4f', naamkarakteristiek, RHO, PVAL));
    grid on;
end

<<<<<<< Updated upstream
%% test test test !!
=======


% dit is nog niet af, het is ons opzetje
% we moeten nog even alle T1 apart gaan doen van T2 en T3 

>>>>>>> Stashed changes






