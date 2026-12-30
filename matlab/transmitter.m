function [bits, symbols, txSignal] = transmitter( ...
    numBits, voltageLevels, samplesPerSymbol)

% TRANSMITTER Generate Gray-coded PAM4 transmission waveform.
%
% Inputs:
%   numBits          - Number of transmitted bits
%   voltageLevels    - PAM4 voltage levels (V)
%   samplesPerSymbol - Oversampling factor
%
% Outputs:
%   bits             - Original binary data
%   symbols          - Gray-coded PAM4 symbol voltages
%   txSignal         - Oversampled transmitter waveform

%% Input Validation

assert(mod(numBits, 2) == 0, ...
    'Number of bits must be even for PAM4 modulation.');

assert(numel(voltageLevels) == 4, ...
    'PAM4 requires exactly four voltage levels.');

%% Generate Binary Data

bits = randi([0 1], 1, numBits);

%% Group Bits into PAM4 Symbols

bitPairs = reshape(bits, 2, []).';

%% Gray-Coded PAM4 Mapping

binaryIndex = 2*bitPairs(:,1) + bitPairs(:,2);

grayMap = [1 2 4 3];

symbols = voltageLevels(grayMap(binaryIndex + 1));

%% Generate Oversampled Waveform

txSignal = repelem(symbols, samplesPerSymbol);

end