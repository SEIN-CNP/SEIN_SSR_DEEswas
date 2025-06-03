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
filename = fullfile(myDataPath.proj_dirinput,'patientlist_data.xlsx');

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

table_characteristic = {};
table_rho = [];
table_p = [];

f = figure;
sgtitle('Spearman correlation');

% to get all characteristics without IQ
all_characteristics = setdiff(characteristics, {'IQ'});

for nChar = 1:length(all_characteristics)
    char_name = all_characteristics{nChar};

    all_IQ = [];
    all_char = [];

    for t = 1:length(timePoints)
        time = timePoints{t};
        IQ_field = ['IQ_' time];
        char_field = [char_name '_' time];

% to only include real datapoints
        if isfield(dataBase, IQ_field) && isfield(dataBase, char_field)
            IQ_value = [dataBase.(IQ_field)];
            char_value = [dataBase.(char_field)];

            valid = ~isnan(IQ_value) & ~isnan(char_value);
            all_IQ = [all_IQ, IQ_value(valid)];
            all_char = [all_char, char_value(valid)];
        end
    end
if numel(all_IQ) >= 2 && numel(all_char) >= 2 %This makes sure all the correlations are checked and gives the spearman when there are more then 2 values for both IQ and Char
    % calculate correlation
    [RHO, PVAL] = corr(all_char', all_IQ', 'Type', 'Spearman', 'Rows', 'complete');
else
    RHO = NaN;
    PVAL = NaN;
end

    table_characteristic{end+1,1} = char_name;
    table_rho(end+1,1) = RHO;
    table_p(end+1,1) = PVAL;

    subplot(2,3,nChar);
    scatter(all_char, all_IQ, 'filled');
    xlabel(char_name, 'Interpreter', 'none');
    ylabel('IQ (alle tijdspunten)', 'Interpreter', 'none');
    title(sprintf('R = %.3f, p = %.3f', RHO, PVAL));
    grid on;
end

% saving figure
Saving_figures_eps = 'figuur_allTimepoints.eps';
Path_to_saving_figures_eps = fullfile(myDataPath.figures, Saving_figures_eps);
print('-vector','-depsc', Path_to_saving_figures_eps);

Saving_figures_png = 'figuur_allTimepoints.png';
Path_to_saving_figures_png = fullfile(myDataPath.figures, Saving_figures_png);
saveas(gcf, Path_to_saving_figures_png);
