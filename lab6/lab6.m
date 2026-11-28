function lab6
% Find the outlines of features on a simulated circuit board.
rng(42,'twister');
out = fileparts(mfilename('fullpath'));
[x,y] = meshgrid(1:480,1:320);
image = 0.26+0.14*x/480+0.06*y/320;
for row = [96,158,220]
    image(y>=row & y<row+7 & x>44 & x<408) = 0.51;
    for col = [75,126,180,302,359,409]
        radius = hypot(x-col,y-row-3);
        image(radius<=12) = 0.68;
        image(radius<=5) = 0.29;
    end
end
image(x>194 & x<286 & y>66 & y<251) = 0.21;
image = imnoise(image,'salt & pepper',0.035);
imwrite(image,fullfile(out,'input.png'));
filtered = medfilt2(image,[3 3],'symmetric');
enhanced = imadjust(filtered,[0.20 0.72],[0 1]);
before = edge(image,'Canny',[0.10 0.25]);
after = edge(enhanced,'Canny',[0.10 0.25]);

spectrum = fftshift(fft2(enhanced));
[height,width] = size(enhanced);
[u,v] = meshgrid(-floor(width/2):ceil(width/2)-1,-floor(height/2):ceil(height/2)-1);
cutoff = 0.14;
mask = hypot(u/width,v/height)<=cutoff;
lowpass = real(ifft2(ifftshift(spectrum.*mask)));

figure('Color','w','Position',[100 100 1200 740]);
tiledlayout(2,3,'TileSpacing','compact');
panels = {image,filtered,enhanced,before,after,lowpass};
titles = ["Noisy circuit board","3 x 3 median","Contrast stretched", ...
    "Canny on input","Canny after preprocessing","FFT low-pass"];
for k = 1:6
    nexttile; imshow(panels{k}); title(titles(k));
end
set(findall(gcf,'Type','text'),'Color','k');
exportgraphics(gcf,fullfile(out,'pipeline.png'),'Resolution',125);
figure('Color','w','Position',[100 100 950 400]);
tiledlayout(1,2,'TileSpacing','compact');
nexttile; imshow(log1p(abs(spectrum)),[]); title('Log-magnitude spectrum');
nexttile; imshow(mask); title('Cutoff = 0.14 cycles/pixel');
set(findall(gcf,'Type','text'),'Color','k');
exportgraphics(gcf,fullfile(out,'spectrum.png'),'Resolution',125);
writetable(table(["Noisy input";"After preprocessing"],[nnz(before);nnz(after)], ...
    'VariableNames',{'Image','Canny_edge_pixels'}),fullfile(out,'metrics.csv'));
fprintf('Edge pixels before: %d | after: %d\n',nnz(before),nnz(after));
end
