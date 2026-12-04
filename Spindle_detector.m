%% Created by Anne Bremmer, Student Technical Medicine University of Twente, 6-11-2025
% Detects sleep spindles in EEG data saved as an edf file.
% Retrieves start- and endtime of each spindle of the LS detector.


% You need the matlab files "edfHeader" and "edfSignals" to load EEG data.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%            Copyright (C) 2007 by Clinical Science Systems                %
%                 http://www.clinicalsciencesystems.com                    %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% You need matlab files "LSM_spindle_detections"
% "LSM_spindle_probabilities" and "LSM_spindle_visualizer to detect and
% visualize sleep spindles in each EEG. Credits to Kramer et al.


clear all
close all

%file with N2 sleep data
filename='Knfdb00040_08_03_21_N2.edf';


%Duration of data fragment you want to analyse. Check generalInfo if
%durationDataRecord = 1 (one datarecord = one second).
startDataRecord=0;
endDataRecord=460;

%Summarizes general info and signal info.
[generalInfo, signalInfo] = edfHeader(filename);
% retrieves channel names
edfLabels = {signalInfo.label};

% Optional: removes spaces from labels for easier use
edfLabels = strtrim(edfLabels);

% You can chose and arrange the channel names in desired order. Names must 
% correspond with edfLabels.
signalNames={'EEG Fz-G2'}; 
[~, idx] = ismember(signalNames, edfLabels);


fs=signalInfo.sampleFrequency;
calibrated=true;

EEG=edfSignals(filename,startDataRecord,endDataRecord,edfLabels(idx),calibrated);

sampleDataRecord=endDataRecord-startDataRecord+1;
nrsamples=sampleDataRecord*fs;
t=(startDataRecord:1/fs:startDataRecord+(nrsamples-1)/fs);


%%
% Converts Volts to microVolts and rotates matrix to align with LSM_spindle_probabilities. 
EEG = EEG';
EEG_volts = EEG * 1e-6;

hdr.info.sfreq    = fs;
hdr.info.ch_names = signalNames

%Chose a parameter file
parameter_file = 'Original_Spindle_Detector'

%narrowband 11-15 Hz (to align with SleepRT results)
options = [];
options.StartFrequency = 11;
options.StopFrequency = 15;

%Runs functions
spindle_prob = LSM_spindle_probabilities(EEG_volts, hdr, parameter_file, options);
spindle_det  = LSM_spindle_detections(spindle_prob);

% Creates matrices with start- and endtimes and duration of sleepspindles.
all_channels  = {};
all_start     = [];
all_end       = [];
all_duration  = [];
ch_total      = [];

for i = 1:length(spindle_det)
    ch_label  = spindle_det(i).label;
    start_sec = spindle_det(i).startSample / spindle_det(i).Fs;
    end_sec   = spindle_det(i).endSample / spindle_det(i).Fs;
    duration  = end_sec - start_sec;

    n_spindles = length(start_sec);
    all_channels = [all_channels; repmat({ch_label}, n_spindles, 1)];
    all_start    = [all_start; start_sec(:)];
    all_end      = [all_end; end_sec(:)];
    all_duration = [all_duration; duration(:)];
    ch_total     = [ch_total; n_spindles(:)];
end

%%
%Opens Excel template to save start- and endtimes and durations.
filename_template_time = 'spindle_time_Knfdb00xx_template.xlsx';

%Adjust the table name to corresponding patient. The data will be saved
%under this name.
table_name_time = 'spindle_time_Knfdb00040_08_03_21_Band.xlsx';

copyfile(filename_template_time,table_name_time);

% Creates table
spindle_table1 = table(all_channels, all_start, all_end, all_duration, ...
                      'VariableNames', {'Channel','StartTime_s','EndTime_s','Duration_s'});

writetable(spindle_table1, table_name_time);

disp(['All spindle timestamps are saved in ' table_name_time]);


%% You can choose to display the marked spindles.
% figure(1)
% LSM_spindle_visualizer(EEG_volts, hdr, spindle_det, 'EEG Fz-G2')


