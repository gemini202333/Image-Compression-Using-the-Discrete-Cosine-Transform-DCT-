clc; clear; close all;

% ---------------------------------
% 1. Read Image (color or grayscale)
% ---------------------------------
img = imread('apple.jpeg');   % <-- change this to your image name

% Convert to grayscale if image is RGB
if size(img, 3) == 3
    img = rgb2gray(img);
end

img = double(img);
[H, W] = size(img);

% Pad image if needed (to make dimensions multiple of 8)
padH = 8 - mod(H,8); if padH == 8, padH = 0; end
padW = 8 - mod(W,8); if padW == 8, padW = 0; end
img_padded = padarray(img, [padH padW], 'post');


% ---------------------------------
% JPEG Quantization Matrix
% ---------------------------------
Q = [
    16 11 10 16 24 40 51 61
    12 12 14 19 26 58 60 55
    14 13 16 24 40 57 69 56
    14 17 22 29 51 87 80 62
    18 22 37 56 68 109 103 77
    24 35 55 64 81 104 113 92
    49 64 78 87 103 121 120 101
    72 92 95 98 112 100 103 99];

QF = 10;                         % Quality Factor (10–100)
Q_scaled = round(Q * (100 / QF));


% ---------------------------------
% 2. Compression (DCT + Quantization)
% ---------------------------------
compressed = zeros(size(img_padded));

for r = 1:8:size(img_padded,1)
    for c = 1:8:size(img_padded,2)
        block = img_padded(r:r+7, c:c+7);

        D = dct2(block);         % DCT
        Dq = round(D ./ Q_scaled);  % Quantization

        compressed(r:r+7, c:c+7) = Dq;
    end
end


% ---------------------------------
% 3. Decompression (Inverse DCT)
% ---------------------------------
reconstructed = zeros(size(img_padded));

for r = 1:8:size(img_padded,1)
    for c = 1:8:size(img_padded,2)
        Dq = compressed(r:r+7, c:c+7);

        D = Dq .* Q_scaled;      % De-quantize
        block = idct2(D);        % Inverse DCT

        reconstructed(r:r+7, c:c+7) = block;
    end
end

reconstructed = reconstructed(1:H, 1:W);   % Remove padding


% ---------------------------------
% 4. Compute MSE, PSNR, Compression Ratio
% ---------------------------------
MSE = mean((img(:) - reconstructed(:)).^2);
PSNR = 10 * log10(255^2 / MSE);

nonZeroOriginal = nnz(img);
nonZeroCompressed = nnz(compressed);
CR = nonZeroOriginal / nonZeroCompressed;


% ---------------------------------
% 5. Display Results
% ---------------------------------
figure;
subplot(1,2,1); imshow(uint8(img)); title('Original Image');
subplot(1,2,2); imshow(uint8(reconstructed)); title('Reconstructed Image');

fprintf("MSE: %.4f\n", MSE);
fprintf("PSNR: %.4f dB\n", PSNR);
fprintf("Compression Ratio: %.2f\n", CR);
