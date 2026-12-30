function [rxSignal, filteredSignal, noise] = channel( ...
    txSignal, fc, Fs, noiseStd)

% CHANNEL Model first-order channel loss and additive noise.
%
% Inputs:
%   txSignal       - Transmitted voltage waveform (V)
%   fc             - Channel cutoff frequency (Hz)
%   Fs             - Simulation sampling frequency (Hz)
%   noiseStd       - Noise standard deviation (V)
%
% Outputs:
%   rxSignal       - Received waveform including noise
%   filteredSignal - Channel output before noise
%   noise          - Additive Gaussian noise

%% Input Validation

assert(fc > 0 && fc < Fs/2, ...
    'Cutoff frequency must be between zero and Fs/2.');

assert(noiseStd >= 0, ...
    'Noise standard deviation must be nonnegative.');

%% First-Order Low-Pass Channel

alpha = exp(-2*pi*fc/Fs);

b = [0, 1-alpha];
a = [1, -alpha];

filteredSignal = filter(b, a, txSignal);

%% Additive White Gaussian Noise

noise = noiseStd * randn(size(filteredSignal));

rxSignal = filteredSignal + noise;

end