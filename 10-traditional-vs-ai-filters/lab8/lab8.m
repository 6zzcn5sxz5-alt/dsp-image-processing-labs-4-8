function lab8
% Compare SqueezeNet with and without traditional color segmentation.
rng(42,'twister');
out = fileparts(mfilename('fullpath'));
image = imread('peppers.png');
lab = rgb2lab(image);
labels = imsegkmeans(single(lab(:,:,2:3)),2);
redness = zeros(1,2);
a = lab(:,:,2);
for k = 1:2
    redness(k) = mean(a(labels==k));
end
[~,selected] = max(redness);
mask = labels==selected;
isolated = image;
isolated(repmat(~mask,1,1,3)) = 0;

net = squeezenet;
inputSize = net.Layers(1).InputSize;
baselineInput = imresize(image,inputSize(1:2));
hybridInput = imresize(isolated,inputSize(1:2));
[baseline,baselineScores] = classify(net,baselineInput);
[hybrid,hybridScores] = classify(net,hybridInput);
figure('Color','w','Position',[100 100 940 740]);
tiledlayout(2,2,'TileSpacing','compact');
nexttile; imshow(image); title('Original image');
nexttile; imshow(mask); title('K-means color mask');
nexttile; imshow(isolated); title('Pixels kept by mask');
nexttile; imshow(hybridInput); title('Resized CNN input');
exportgraphics(gcf,fullfile(out,'hybrid.png'),'Resolution',125);
results = table(["Original";"Color masked"],[string(baseline);string(hybrid)], ...
    [max(baselineScores);max(hybridScores)],'VariableNames',{'Input','TopClass','Confidence'});
disp(results);
writetable(results,fullfile(out,'predictions.csv'));
end
