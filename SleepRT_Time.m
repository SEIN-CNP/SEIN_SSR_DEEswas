%% Created by Anne Bremmer, Student Technical Medicine University of Twente, 6-11-2025
% retrieves start- and endtime of each spindle of SleepRT.
% See instruction file "Excel events SleepRT naar Sleep spindles (s)" for
% more information about the Excel template

clear all;
close all;

%load data (xlsx file)
Events = readtable("Time_SRT_Knfdb00040_08_03_21.xlsx");

all_start_RT     = [];
all_end_RT       = [];

% Starttime and duration of N2-sleep fragments from BrainQuick HH:MM:ss:SSSSSS
% 6 decimals, since SleepRT spindle times are displayed with 6 decimals.
% Needs to be adjusted for each EEG
N2_start1  = '20:20:19.847000';
N2_dure1   = '00:03:50.051000';
N2_start2  = '06:27:55.3230000';
N2_dure2   = '00:03:50.527000';

%Calculate parameters en create end-time of N2 sleep
start1  = duration(N2_start1, 'InputFormat','hh:mm:ss.SSS');
dure1   = duration(N2_dure1, 'InputFormat','hh:mm:ss.SSS');
end1    = start1 + dure1;
start2  = duration(N2_start2, 'InputFormat','hh:mm:ss.SSS');
dure2   = duration(N2_dure2, 'InputFormat','hh:mm:ss.SSS');
end2    = start2 + dure2;

%Search for spindles in Fz channel in Excel file within the stated start
%and end-times of the N2-sleep and save as matrix.
for i = 1:height(Events)
    if ~(strcmp(Events.SubType{i}, 'Spindle') && strcmp(Events.CH1{i}, 'Fz'))
        continue
    end
    
    Start_time = Events.Start{i}(end-14:end);
    End_time = Events.End{i}(end-14:end);

    if ~((Start_time >= start1 && Start_time <= end1) || (Start_time >= start2 && Start_time <= end2));
        continue
    end

    all_start_RT = [all_start_RT; Start_time];
    all_end_RT = [all_end_RT; End_time];
end

%%
%Template Excel
filename_template_time_RT = 'spindle_time_SRT_Knfdb000xx_template.xlsx';

%New file name where data is saved
table_name_time_RT = 'spindle_time_SRT_Knfdb00040_08_03_21.xlsx';

copyfile(filename_template_time_RT,table_name_time_RT);

% Creates a table with timestamps of start- and endtime of each spindle
spindle_table_RT = table(all_start_RT, all_end_RT, ...
                      'VariableNames', {'Start','End'});

writetable(spindle_table_RT, table_name_time_RT);

disp(['All spindle timestamps of SleepRT channel Fz are saved in ' table_name_time_RT]);




