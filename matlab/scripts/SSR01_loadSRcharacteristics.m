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
characteristics = readtable(fullfile(myDataPath.proj_dirinput,'karakteristieken.xlsx'),'VariableNamingRule','preserve');
quantities = characteristics.Karakteristieken;

for nSubj = 1:size(subSelect,1)
    
    dataBase(nSubj).subj = subSelect.onderzoeksnummer{nSubj};
    dataBase(nSubj).sex = subSelect.geslacht{nSubj};
    dataBase(nSubj).age = subSelect.("leeftijd tijdens EEG")(nSubj);
    filename1 = fullfile(myDataPath.proj_dirinput,'patientexcel_deeSWAS(dummy).xlsx');
    sheetName1 = subSelect.onderzoeksnummer{nSubj};
    tmpCharacteristics = readtable(filename1, 'Sheet', sheetName1, 'VariableNamingRule','preserve');
   
    for i=1:length(quantities)
        name_characteristic1 = quantities{i};
        dataBase(nSubj).(name_characteristic1) = tmpCharacteristics.(name_characteristic1);
    end
end

%% good luck with writing first analysis :)
% begin analyse
%% 

timestamps = {'T1', 'T2', 'T3'};

table_timestamp = {};
table_characteristic = {};
table_rho = [];
table_p = [];

for t = 1:length(timestamps)
    time = timestamps{t};
    IQ_time = ['IQ_' time];
    IQ = [dataBase.(IQ_time)];

    characters_t = quantities(endsWith(quantities, ['_' time]));
    characters_t(strcmp(characters_t, IQ_time)) = [];

    for i = 1:length(characters_t)
        name_characteristic = characters_t{i};
        values = [dataBase.(name_characteristic)];

        [RHO, PVAL] = corr(values', IQ', 'Type', 'Spearman', 'Rows', 'complete');

        table_timestamp{end+1,1} = time;
        table_characteristic{end+1,1} = name_characteristic;
        table_rho(end+1,1) = RHO;
        table_p(end+1,1) = PVAL;

        f = figure(t) 
        sgtitle(['Scatterplots for timestamp: ' time])
        subplot(3,5,i);         
        scatter(values, IQ, 'filled');
        xlabel(name_characteristic, 'Interpreter', 'none');
        ylabel(IQ_time);
        title(sprintf('Spearman correlation (%s) with %s: R = %.3f, p = %.3f', time, name_characteristic, RHO, PVAL));
        grid on;

        Saving_figures = ['figuur_' num2str(t) '.png']
        Path_to_saving_figures = fullfile(myDataPath.figures, Saving_figures);
        saveas(f, Path_to_saving_figures);

    end
end

Spearman_table = table(table_timestamp, table_characteristic, table_rho, table_p, ...
    'VariableNames', {'Time', 'Characteristic', 'Rho', 'PValue'});

% wat we hier doen is de karakteristieken inladen en ook vervolgens deze
% correleren met de IQ van die tijd
% eerste stukje is alles inladen
% tweede stukje is spearman correlatie + meteen een leuk grafiekje!


%% frequenties ofzo

% for t=1:length(tijdstippen)
%     tijd = tijdstippen{t};
%     IQ_tijd = ['IQ_'tijd]
%     IQ = [dataBase.(IQ_tijd)]
%     gemiddelde_frequentie_tijd = []
% Gemiddelde_frequentie = mean(Frequenties.knfDb00011);
% FastSpindles = Frequenties.knfDb00011(Frequenties.knfDb00011 > 12);
% aantal = numel(FastSpindles);
% 
% 

%% spearmans opslaan

File_saving_spearman = 'Spearman_outcome.xlsx';
Path_to_saving_spearman = fullfile(myDataPath.proj_diroutput, File_saving_spearman);
writetable(Spearman_table, Path_to_saving_spearman); %saves spearman in given path as an excel

%% opslaan figuren

%Saving_figures = 'Figures_analysis.png';
%Path_to_saving_figures = fullfile(myDataPath.figures, Saving_figures);
%saveas(f, Path_to_saving_figures);

