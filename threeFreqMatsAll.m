function [X1i, X2i, Zi, NUM1, NUM2, DEN, CON1, CON2, mask] = threeFreqMatsAll(fromFreqs, toFreqs)
%THREEFREQMATSALL Find resonant three-frequency interactions.
%   [X1i, X2i, Zi, NUM1, NUM2, DEN, CON1, CON2, mask] = ...
%       THREEFREQMATSALL(fromFreqs, toFreqs)
%   searches for resonant relations of the form
%
%       k1*f1 + k2*f2 ≈ m*ft
%
%   among all distinct triples drawn from FROMFREQS x FROMFREQS x TOFREQS.
%   The function returns padded matrices indexed by target frequency, where
%   each row lists all resonant source-frequency pairs that drive that
%   target. Negative coefficients are encoded via the logical conjugation
%   masks CON1 and CON2; NUM1 and NUM2 are returned as positive exponents.
%
%   If TOFREQS is omitted, the function uses TOFREQS = FROMFREQS.
%
%   This function is designed for constructing the three-frequency coupling
%   terms used in the tonality-network simulations.

if nargin < 2
    toFreqs = fromFreqs;
end

fromFreqs = fromFreqs(:);
toFreqs = toFreqs(:);

nFrom = numel(fromFreqs);
nTo = numel(toFreqs);
tol = 0.01;

% Candidate resonance templates. Each row defines
%   k1 * f1 + k2 * f2 ≈ m * ft
k1 = [ 1,  1,  1,  1,  1,  1,  2,  1,  1, -1,  2,  2, -2]';
k2 = [ 1, -1,  1, -1,  2, -2, -1,  3, -3,  3,  3, -3,  3]';
m  = [ 1,  1,  2,  2,  1,  1,  1,  1,  1,  1,  1,  1,  1]';

[F1, F2, Ft] = ndgrid(fromFreqs, fromFreqs, toFreqs);

linearIdx = [];
K1 = [];
K2 = [];
M = [];

for ii = 1:numel(k1)
    isDistinctTriple = (F1 ~= F2) & (F1 ~= Ft) & (F2 ~= Ft);
    respectsOrdering = abs(k1(ii) * F1) >= abs(k2(ii) * F2);
    isResonant = abs(k1(ii) * F1 + k2(ii) * F2 - m(ii) * Ft) < m(ii) * Ft * tol;

    idx = find(isDistinctTriple & respectsOrdering & isResonant);

    linearIdx = [linearIdx; idx]; %#ok<AGROW>
    K1 = [K1; repmat(k1(ii), size(idx))]; %#ok<AGROW>
    K2 = [K2; repmat(k2(ii), size(idx))]; %#ok<AGROW>
    M = [M; repmat(m(ii), size(idx))]; %#ok<AGROW>
end

% Decode linear indices back to source/target indices.
[f1Idx, f2Idx, ftIdx] = ind2sub([nFrom, nFrom, nTo], linearIdx);

% Sort by target frequency so we can pack each target's interactions row-wise.
[ftIdx, sortOrder] = sort(ftIdx);
f1Idx = f1Idx(sortOrder);
f2Idx = f2Idx(sortOrder);
K1 = K1(sortOrder);
K2 = K2(sortOrder);
M = M(sortOrder);

% Preallocate padded output matrices.
countsPerTarget = accumarray(ftIdx, 1, [nTo, 1]);
maxCount = max([countsPerTarget; 0]);

X1i = zeros(nTo, maxCount);
X2i = zeros(nTo, maxCount);
Zi = zeros(nTo, maxCount);
NUM1 = zeros(nTo, maxCount);
NUM2 = zeros(nTo, maxCount);
DEN = zeros(nTo, maxCount);

slot = zeros(nTo, 1);
for nn = 1:numel(ftIdx)
    row = ftIdx(nn);
    slot(row) = slot(row) + 1;
    col = slot(row);

    X1i(row, col) = f1Idx(nn);
    X2i(row, col) = f2Idx(nn);
    Zi(row, col) = row;
    NUM1(row, col) = K1(nn);
    NUM2(row, col) = K2(nn);
    DEN(row, col) = M(nn);
end

mask = X1i > 0;

% Downstream code cannot index with zeros, so padded zeros are replaced with
% ones. The mask ensures padded entries are still ignored logically.
X1i(X1i == 0) = 1;
X2i(X2i == 0) = 1;
Zi(Zi == 0) = 1;
DEN(DEN == 0) = 1;

% Negative coefficients correspond to complex conjugation of the relevant
% source variable. Store that separately, then return positive exponents.
CON1 = NUM1 < 0;
CON2 = NUM2 < 0;
NUM1 = abs(NUM1);
NUM2 = abs(NUM2);
end
