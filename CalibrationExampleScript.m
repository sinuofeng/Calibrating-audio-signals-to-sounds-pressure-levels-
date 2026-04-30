% This code is an example of calibrating an audio file to 
% SPLs in A-weighitng, third octave bands, logged 1 ms.
% This set of code are adapted from octave in MATLAB file exchange 
% Link to the source code - https://uk.mathworks.com/matlabcentral/fileexchange/69-octave?status=SUCCESS
% Modification was made in script filtbank.m to achieve better resutls
% analysis filter order changed to N = 7
% Last modification: 30/04/2026

%% Calibrate recording gain
[calitone,fs] = audioread('94dBtone.wav');
% Set integration time
T = 0.1; 
% Apply one-third octave filter
[P_tone,F] = filtbank(calitone,fs,T,'extended');
% Find level at 1 kHz
cal_1k = mean(P_tone(:,17)); 
% Calculate offset gain
offset_tone = 94 - cal_1k;

%% Calibrate WTN 
% Read in WTN recording
[M30_WTN,fs] = audioread('Example_WTNrecording.wav');
% Set integration time
T = 0.1;
% Apply A-weighting filter
[B,A] = adsgn(fs); 
M30_WTN_A = filter(B,A,M30_WTN); 
% Apply one-third octave filter
[P_WTN,F] = filtbank(M30_WTN_A,fs,T,'extended');
% Calibrate WTN to recording gain
P_WTN = P_WTN + offset_tone;

%% For the further analysis to input calibrated levels to IOA AMWG method
% Sum logarithmically to obtain a band-pass filtered levels
% 50 - 200 Hz col 4-10
% 100 - 400 Hz col 7-13
% 200 - 800 Hz col 10-16

% Convert dB values to linear scale
SPL_linear = 10.^(P_WTN / 10);

% Sum linear values
sum_linear_low = 10 * log10(sum(SPL_linear(:,4:10)'));
sum_linear_mid = 10 * log10(sum(SPL_linear(:,7:13)'));
sum_linear_high = 10 * log10(sum(SPL_linear(:,10:16)'));

% Write values into a txt file
writematrix(sum_linear_low','lowfreqdata.txt')
writematrix(sum_linear_mid','midfreqdata.txt')
writematrix(sum_linear_high','highfreqdata.txt')