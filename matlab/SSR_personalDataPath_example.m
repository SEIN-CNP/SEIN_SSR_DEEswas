%% THIS IS AN EXAMPLE FILE
% copy this one and fill in your own datapaths

function myDataPath = SSR_personalDataPath_example()

% function that contains local data path, is ignored in .gitignore

myDataPath.proj_dirinput = '/datapath/to/EEG/data/in/bids/';
myDataPath.proj_diroutput = '/where/you/would/like/to/save/derivatives/';
myDataPath.figures = '/where/you/would/like/to/save/figures/';

addpath('/blabla/git_rep/fieldtrip/')
ft_defaults

if exist('\blabla\gitRep\Spindle-Detector-Method\','dir')
    addpath(genpath('\blabla\gitRep\Spindle-Detector-Method\'))
else
    error('Please add https://github.com/SEIN-CNP/Spindle-Detector-Method to your repositories. This is needed for analysis.')
end

end