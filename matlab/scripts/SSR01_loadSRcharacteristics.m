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
    dataBase(nSubj).age = subSelect.("leeftijd tijdens EEG"){nSubj};

    tmpCharacteristics = readtable(fullfile(myDataPath.proj_dirinput,...
        [subSelect.onderzoeksnummer{nSubj} '_SR.xlsx']),'VariableNamingRule','preserve'); % name files knfDb00011_SR.xlsx etc. 

    % fill these characteristics in the dataBase structure
    dataBase(nSubj).SRrate = tmpCharacteristics.SRrate; 
end

%% good luck with writing first analysis :)

