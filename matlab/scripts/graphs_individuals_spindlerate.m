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

subSelect = readtable(fullfile(myDataPath.proj_dirinput,'patientlist_SSRdeeSWAS1.xlsx'),'VariableNamingRule','preserve');
filename = fullfile(myDataPath.proj_dirinput,'patientlist_data_final.xlsx');

dataBase = struct();
EEGdatum = 'EEGdate';

for nSubj = 1:size(subSelect,1)
    
    dataBase(nSubj).subj = subSelect.onderzoeksnummer{nSubj};
    dataBase(nSubj).sex = subSelect.geslacht{nSubj};
    dataBase(nSubj).age = subSelect.("leeftijd tijdens EEG")(nSubj);
    dataBase(nSubj).birthday = subSelect.birthday(nSubj);
    
    sheetSubj = subSelect.onderzoeksnummer{nSubj};
    tmpCharacteristics = readtable(filename, 'Sheet', sheetSubj, 'VariableNamingRule','preserve'); %This line reads a table from an Excel file into the variable tmpCharacteristics
    
    characteristics = tmpCharacteristics{:,1}; %extracts all rows from the first column from tmpCharacteristics
    timePoints = tmpCharacteristics.Properties.VariableNames(2:end); %this extracts the timepoints (T1, T2, etc.), starting from the second column till the end

   for nChar = 1:length(characteristics)
       name_characteristic = characteristics{nChar};
       isDate = strcmpi(name_characteristic, EEGdatum);
      for nTime = 1:length(timePoints)
          fieldname = matlab.lang.makeValidName([name_characteristic '_' timePoints{nTime}]);
          value = tmpCharacteristics{nChar, nTime + 1}; 
          if isDate && isnumeric(value) && value > 1
              value = datetime(value, 'ConvertFrom', 'excel');
          end
          dataBase(nSubj).(fieldname) = value;
      end
   end
end


%%
for iSubj = 1:length(dataBase)
    subjData = dataBase(iSubj);
    subjID = subjData.subj;

    iqFields = fieldnames(subjData);
    iqFields = iqFields(contains(iqFields, 'IQ_'));

    swiFields = fieldnames(subjData);
    swiFields = swiFields(contains(swiFields, 'SWI_'));

    spindlerateFields = fieldnames(subjData);
    spindlerateFields = spindlerateFields(contains(spindlerateFields, 'SpindleRate_'));

    eegFields = fieldnames(subjData);
    eegFields = eegFields(contains(eegFields, 'EEGdate_'));

    eegDates = datetime.empty;
    for i = 1:length(eegFields)
        eeg = subjData.(eegFields{i});
        if iscell(eeg), eeg = eeg{1}; end
        if isdatetime(eeg)
            eegDates(end+1) = eeg;
        end
    end

    if isempty(eegDates)
        continue
    end

    firstEEG = min(eegDates);

    iqValues = []; iqMonths = [];
    swiValues = []; swiMonths = [];
    spindlerateValues = []; spindlerateMonths = [];

    for i = 1:length(iqFields)
        timeSuffix = extractAfter(iqFields{i}, 'IQ_');
        eegField = ['EEGdate_' timeSuffix];
        swiField = ['SWI_' timeSuffix];
        spindlerateField = ['SpindleRate_' timeSuffix];

        if isfield(subjData, eegField)
            eeg = subjData.(eegField);
            if iscell(eeg), eeg = eeg{1}; end
            if ~isdatetime(eeg)
                continue
            end
            months = calmonths(between(firstEEG, eeg, 'months'));
        else
            continue
        end

        iq = subjData.(iqFields{i});
        if iscell(iq), iq = iq{1}; end
        if isnumeric(iq) && isscalar(iq)
            iqValues(end+1) = iq;
            iqMonths(end+1) = months;
        end

        if isfield(subjData, swiField)
            swi = subjData.(swiField);
            if iscell(swi), swi = swi{1}; end
            if isnumeric(swi) && isscalar(swi) && ~isnan(swi)
                swiValues(end+1) = swi;
                swiMonths(end+1) = months;
            end
        end

        if isfield(subjData, spindlerateField)
            spindlerate = subjData.(spindlerateField);
            if iscell(spindlerate), spindlerate = spindlerate{1}; end
            if isnumeric(spindlerate) && isscalar(spindlerate)
                spindlerateValues(end+1) = spindlerate;
                spindlerateMonths(end+1) = months;
            end
        end
    end

    if isempty(iqValues) && isempty(swiValues) && isempty(spindlerateValues)
        continue
    end

    %%

    % Plot
    fig = figure('Name', subjID, 'Color', 'w','NumberTitle', 'off');
    colorSWI = [1 0.75 0]; %oranje
    colorSpindleRate = [0 0.5 0.5]; %blauw
    colorIQ = [1 0 0]; %rood

    ax1 = axes;
    hold(ax1, 'on')
    plot(ax1, iqMonths, iqValues, '-o', 'Color', colorIQ , 'LineWidth', 2);
    ylabel(ax1, 'TIQ');
    ylim(ax1, [0 150]);
    ax1.YColor = colorIQ;
    ax1.XColor = 'k';
    xlabel(ax1, 'Time after first EEG (months)');
    title(['Patiënt ' subjID], 'Interpreter', 'none');
    grid(ax1,'on');
    ax1_pos = ax1.Position;

    ax2 = axes('Position', ax1_pos, ...
           'YAxisLocation','right', ...
           'Color','none', ...
           'XColor','none', ...
           'YColor',colorSWI);
    
    hold(ax2,'on')
    plot(ax2, swiMonths, swiValues, '-o', 'Color', colorSWI, 'LineWidth', 2);
    ylim(ax2, [0 100]);
    ylabel(ax2, 'SWI (%)');

    ax3 = axes('Position', ax1_pos, ...
               'YAxisLocation','right', ...
               'Color','none', ...
               'XColor','none', ...
               'YColor','none');
    hold(ax3,'on')
    plot(ax3, spindlerateMonths, spindlerateValues, '-o', 'Color', colorSpindleRate , 'LineWidth', 2);
    ylim(ax3, [0 50]);
    ylabel(ax3, 'SpindleRate (n/min)');

    ax4_pos = ax1_pos + [0.05 0 0 0];

    ax4 = axes('Position', ax4_pos, ...
               'YAxisLocation','right', ...
               'Color','none', ...
               'XColor','none', ...
               'YColor', colorSpindleRate);
    hold(ax4,'on')
    ylim(ax4, [0 50]);
    ylabel(ax4, 'SpindleRate (n/min)');

    linkaxes([ax1 ax2 ax3 ax4],'x');

    saveDir = 'C:\Users\hanna\OneDrive\Documenten\TGO\data_analyse\figures_individu\SpindleRate';
    saveName = fullfile(saveDir, [subjID '_plot']);
    saveas(fig, [saveName '.fig']);
    saveas(fig, [saveName '.png']);
    saveas(fig, [saveName '.eps']);
end


