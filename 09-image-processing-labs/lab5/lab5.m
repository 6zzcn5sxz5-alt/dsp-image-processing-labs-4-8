function lab5
% Compare edge maps and label Otsu foreground with 8-connectivity.
out = fileparts(mfilename('fullpath'));
image = im2double(im2gray(imread('peppers.png')));
sobel = edge(image,'Sobel');
prewitt = edge(image,'Prewitt');
canny = edge(image,'Canny',[0.05 0.2]);
logEdges = edge(image,'log');
names = ["Sobel","Prewitt","Canny","Laplacian of Gaussian"];
maps = {sobel,prewitt,canny,logEdges};
figure('Color','w','Position',[100 100 1000 720]);
tiledlayout(2,2,'TileSpacing','compact');
for k = 1:4
    nexttile; imshow(maps{k}); title(sprintf('%s (%d pixels)',names(k),nnz(maps{k})));
end
set(findall(gcf,'Type','text'),'Color','k');
exportgraphics(gcf,fullfile(out,'edges.png'),'Resolution',125);

threshold = graythresh(image);
mask = imbinarize(image,threshold);
[labels,count] = bwlabel(mask,8);
figure('Color','w','Position',[100 100 1200 375]);
tiledlayout(1,3,'TileSpacing','compact');
nexttile; imshow(image); title('Grayscale input');
nexttile; imshow(mask); title(sprintf('Otsu threshold %.3f',threshold));
nexttile; imshow(label2rgb(labels,'jet','k')); title(sprintf('%d connected regions',count));
set(findall(gcf,'Type','text'),'Color','k');
exportgraphics(gcf,fullfile(out,'segmentation.png'),'Resolution',125);
measurements = [names + " edge pixels", "Otsu threshold (0-1)", ...
    "Foreground percent", "8-connected components"]';
values = [cellfun(@nnz,maps), threshold, 100*nnz(mask)/numel(mask), count]';
writetable(table(measurements,values,'VariableNames',{'Measurement','Value'}), ...
    fullfile(out,'metrics.csv'));
fprintf('Otsu threshold: %.6f | regions: %d | foreground: %.2f%%\n', ...
    threshold,count,100*nnz(mask)/numel(mask));
end
