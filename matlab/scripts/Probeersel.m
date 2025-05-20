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
    tmpCharacteristics = readtable(filename, 'Sheet', sheetSubj, 'VariableNamingRule','preserve'); %This line reads a table from an Excel file into the variable tmpCharacteristics
    
    characteristics = tmpCharacteristics{:,1}; %extracts all rows from the first column from tmpCharacteristics
    timePoints = tmpCharacteristics.Properties.VariableNames(2:end); %this extracts the timepoints (T1, T2, etc.), starting from the second column till the end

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

table_timestamp = {};
table_characteristic = {};
table_rho = [];
table_p = [];

% runs the timepoints for all the timepoints with a value for IQ
for t = 1:length(timePoints)
    time = timePoints{t};
    IQ_field = ['IQ_' time];

    % Checks if field exists
    % if ~isfield(dataBase, IQ_field)
    %     warning(['Veld ' IQ_field ' bestaat niet in dataBase.']);
    %     continue
    % end

    IQ = [dataBase.(IQ_field)];

    % Gets all fieldnames from dataBase
    allFields = fieldnames(dataBase);
     
    % Finds characteristics for different timepoints (_T1, _T2, etc.)
    fields_at_time = allFields(endsWith(allFields, ['_' time]));  
    
    % Excludes IQ
    characters_t = setdiff(fields_at_time, {IQ_field}); % returns the elements in fields_at_time that are not in IQ_field

    f = figure(t)
    sgtitle(['Spearman correlations for timestamp: ' time])

    for nChar = 1:length(characters_t)
        name_characteristic = characters_t{nChar};
        characteristics_values = [dataBase.(name_characteristic)];

        [RHO, PVAL] = corr(characteristics_values', IQ', 'Type', 'Spearman', 'Rows', 'complete');

        table_timestamp{end+1,1} = time;
        table_characteristic{end+1,1} = name_characteristic;
        table_rho(end+1,1) = RHO;
        table_p(end+1,1) = PVAL;

        subplot(2,3,nChar);         
        scatter(characteristics_values, IQ, 'filled');
        xlabel(name_characteristic, 'Interpreter', 'none');
        ylabel(IQ_field, 'Interpreter', 'none');
        title(sprintf('R = %.3f, p = %.3f', RHO, PVAL));
        grid on;
    end

    % Saving figures...
    %as eps:
    Saving_figures_eps = ['figuur_' time '.eps'];
    Path_to_saving_figures_eps = fullfile(myDataPath.figures, Saving_figures_eps);
    print('-vector','-depsc', Path_to_saving_figures_eps);

    %as pdf:
    %Saving_figures_pdf = ['figuur_' time '.pdf'];
    %Path_to_saving_figures_pdf = fullfile(myDataPath.figures, Saving_figures_pdf);
    %print('-vector','-dpdf', Path_to_saving_figures_pdf);

    %as png:
    Saving_figures_png = ['figuur_' time '.png'];
    Path_to_saving_figures_png = fullfile(myDataPath.figures, Saving_figures_png);
    saveas(gcf, Path_to_saving_figures_png);
    
end

%% Saving Spearman results
% Spearman_table = table(table_timestamp, table_characteristic, table_rho, table_p, ...
%    'VariableNames', {'Time', 'Characteristic', 'Rho', 'PValue'}); % Makes table from spearman results
% 
% File_saving_spearman = 'Spearman_outcome.xlsx';
% Path_to_saving_spearman = fullfile(myDataPath.proj_diroutput, File_saving_spearman);
% writetable(Spearman_table, Path_to_saving_spearman); %saves spearman in given path as an excel

File_saving_spearman = 'Spearman_outcome.xlsx';
Path_to_saving_spearman = fullfile(myDataPath.proj_diroutput, File_saving_spearman);
Spearman_table = table(table_characteristic, table_rho, table_p, ...
    'VariableNames',{'Characteristic', 'Rho','PValue' });
for sp = 1:length(timePoints)
    sheetName = timePoints{sp};
    writetable(Spearman_table, Path_to_saving_spearman, "Sheet", sheetName); %saves spearman in given path as an excel
end