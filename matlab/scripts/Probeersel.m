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

subSelect = readtable(fullfile(myDataPath.proj_dirinput,'patientlist_SSRdeeSWAS.xlsx'),'VariableNamingRule','preserve');
filename = fullfile(myDataPath.proj_dirinput,'Probeersel_Excel.xlsx');

dataBase = struct();

for nSubj = 1:size(subSelect,1)
    
    dataBase(nSubj).subj = subSelect.onderzoeksnummer{nSubj};
    dataBase(nSubj).sex = subSelect.geslacht{nSubj};
    dataBase(nSubj).age = subSelect.("leeftijd tijdens EEG")(nSubj);
    
    sheetSubj = subSelect.onderzoeksnummer{nSubj};
    tmpCharacteristics = readtable(filename, 'Sheet', sheetSubj, 'VariableNamingRule','preserve');
    
    characteristics = tmpCharacteristics{:,1};
    timePoints = tmpCharacteristics.Properties.VariableNames(2:end);

   for nChar = 1:length(characteristics)
       name_characteristic = characteristics{nChar};

      for nTime = 1:length(timePoints)
          fieldname = matlab.lang.makeValidName([name_characteristic '_' timePoints{nTime}]);
          value = tmpCharacteristics{nChar, nTime + 1}; 
          dataBase(nSubj).(fieldname) = value;
      end
   end
end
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
 
     characters_t = characteristics(endsWith(characteristics, ['_' time]));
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
         sgtitle(['Spearman correlations for timestamp: ' time])
         subplot(2,3,i);         
         scatter(values, IQ, 'filled');
         xlabel(name_characteristic, 'Interpreter', 'none');
         ylabel(IQ_time);
         title(sprintf('R = %.3f, p = %.3f', RHO, PVAL));
         grid on;
 
         Saving_figures = ['figuur_' num2str(t) '.png']
         Path_to_saving_figures = fullfile(myDataPath.figures, Saving_figures);
         saveas(f, Path_to_saving_figures);
 
     end
 end
 
 Spearman_table = table(table_timestamp, table_characteristic, table_rho, table_p, ...
   'VariableNames', {'Time', 'Characteristic', 'Rho', 'PValue'});
%% 
timestamps = {'T1', 'T2', 'T3'};

table_timestamp = {};
table_characteristic = {};
table_rho = [];
table_p = [];

for t = 1:length(timestamps)
    time = timestamps{t};
    IQ_field = ['IQ_' time];

    % Check of veld bestaat
    if ~isfield(dataBase, IQ_field)
        warning(['Veld ' IQ_field ' bestaat niet in dataBase.']);
        continue
    end

    IQ = [dataBase.(IQ_field)];

    % Haal alle veldnamen uit dataBase
    allFields = fieldnames(dataBase);

    % Zoek karakteristieken met _T1, _T2, ...
    fields_at_time = allFields(endsWith(allFields, ['_' time]));
    
    % Sluit IQ zelf uit
    characters_t = setdiff(fields_at_time, {IQ_field});

    figure(t)
    sgtitle(['Spearman correlations for timestamp: ' time])

    for i = 1:length(characters_t)
        name_characteristic = characters_t{i};
        values = [dataBase.(name_characteristic)];

        [RHO, PVAL] = corr(values', IQ', 'Type', 'Spearman', 'Rows', 'complete');

        table_timestamp{end+1,1} = time;
        table_characteristic{end+1,1} = name_characteristic;
        table_rho(end+1,1) = RHO;
        table_p(end+1,1) = PVAL;

        subplot(2,3,i);         
        scatter(values, IQ, 'filled');
        xlabel(name_characteristic, 'Interpreter', 'none');
        ylabel(IQ_field, 'Interpreter', 'none');
        title(sprintf('R = %.3f, p = %.3f', RHO, PVAL));
        grid on;
    end

    % Opslaan na de hele figuur gevuld is
    Saving_figures = ['figuur_' time '.png'];
    Path_to_saving_figures = fullfile(myDataPath.figures, Saving_figures);
    saveas(gcf, Path_to_saving_figures);
end

% Maak tabel van de resultaten
Spearman_table = table(table_timestamp, table_characteristic, table_rho, table_p, ...
   'VariableNames', {'Time', 'Characteristic', 'Rho', 'PValue'});
