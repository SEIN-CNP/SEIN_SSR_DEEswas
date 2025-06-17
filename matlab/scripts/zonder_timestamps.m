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
filename = fullfile(myDataPath.proj_dirinput,'patientlist_data_final.xlsx');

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

% You could add the two lines below if you want to use the subplot further on  
%f = figure; 
%sgtitle('Spearman correlation');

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

    %subplot(2,3,nChar); % If you want all plots in one figure one could use this line instead of the one below
    figure('Name', char_name, 'NumberTitle','off'); %'off' to not get figure_number infront of the name
    hold on;
    %This to make sure every subjects gets a different color in the plot
    cmap = colorcube(length(dataBase)); %Generate color per subject
    legend_handles = [];
    legend_labels = {};

    for subjIdx = 1:length(dataBase)
    x_vals = [];
    y_vals = [];

    for t = 1:length(timePoints)
        time = timePoints{t};
        IQ_field = ['IQ_' time];
        char_field = [char_name '_' time];

        if isfield(dataBase(subjIdx), IQ_field) && isfield(dataBase(subjIdx), char_field)
            IQ_val = dataBase(subjIdx).(IQ_field);
            char_val = dataBase(subjIdx).(char_field);

            if isscalar(IQ_val) && isscalar(char_val) && ~isnan(IQ_val) && ~isnan(char_val) %This checks if the values are both scalar or not a number
                x_vals(end+1) = char_val;
                y_vals(end+1) = IQ_val;
            end
        end
    end

    % Plot the subjects in different colors
    if ~isempty(x_vals)
        h = plot(x_vals, y_vals,'o', 'MarkerEdgeColor','k', 'MarkerFaceColor', cmap(subjIdx,:), 'LineStyle', 'none');
        legend_handles(end+1) = h;
        legend_labels{end+1} = dataBase(subjIdx).subj;
    end
end

    xlabel(char_name, 'Interpreter', 'none');
    ylabel('TIQ', 'Interpreter', 'none');
    title({['Spearman correlation: ' char_name ' - TIQ']; sprintf('R = %.3f, p = %.3f', RHO, PVAL)}, 'Interpreter', 'none');
    grid on;

    %This makes sure if the subject is not included, it is also not included in the legend
    if ~isempty(legend_handles)
        legend(legend_handles, legend_labels, 'Interpreter', 'none', 'Location', 'bestoutside'); %place legend outside so it doesn't overlap with plotted data
    end

    hold off;

% saving all figures seperate
%as .eps
safe_char_name = matlab.lang.makeValidName(char_name);
eps_filename = fullfile(myDataPath.figures, ['figure_final_' safe_char_name '.eps']);
print(gcf, '-depsc', '-vector', eps_filename);

%as .png
png_filename = fullfile(myDataPath.figures, ['figure_final_' safe_char_name '.png']);
saveas(gcf, png_filename);

%as .fig to reopen in MATLAB
%fig_filename = fullfile(myDataPath.figures, ['figure_final_' safe_char_name '.fig']);
%saveas(gcf, fig_filename);
end

% saving figures when using the subplot
%Saving_figures_eps = 'figuur_allTimepoints.eps';
%Path_to_saving_figures_eps = fullfile(myDataPath.figures, Saving_figures_eps);
%print('-vector','-depsc', Path_to_saving_figures_eps);

%Saving_figures_png = 'figuur_allTimepoints.png';
%Path_to_saving_figures_png = fullfile(myDataPath.figures, Saving_figures_png);
%saveas(gcf, ['plot_' char_name '.png'], Path_to_saving_figures_png);
