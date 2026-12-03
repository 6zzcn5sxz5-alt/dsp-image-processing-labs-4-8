function sid_demo(modelFile)
% Run the MathWorks pretrained SID network on the supplied RGB example.
out = fileparts(mfilename('fullpath'));
if nargin<1
    modelFolder = fullfile(out,'model');
    modelFile = fullfile(modelFolder,'trainedLowLightCameraPipelineNet.mat');
    if ~isfile(modelFile)
        if ~isfolder(modelFolder), mkdir(modelFolder); end
        url = "https://ssd.mathworks.com/supportfiles/vision/data/" + ...
            "trainedLowLightCameraPipelineDlnetwork.zip";
        archive = websave(fullfile(modelFolder,'sid.zip'),url);
        unzip(archive,modelFolder);
    end
end
model = load(modelFile,'netTrained');
source = im2single(imresize(imread(fullfile(out,'Example_03.png')),[512 512]));
dark = 0.03*source;
rng(42);
noisy = imnoise(dark,'gaussian',0,0.002);
enhanced = inferSid(model.netTrained,noisy);
% This example is already dark. Test the same network without darkening it again.
direct = inferSid(model.netTrained,source);
imwrite(noisy,fullfile(out,'dark_input.png'));
imwrite(enhanced,fullfile(out,'simulated_enhanced.png'));
imwrite(direct,fullfile(out,'enhanced.png'));
figure('Color','w','Position',[100 100 1380 450]);
tiledlayout(1,4,'TileSpacing','compact','Padding','compact');
images = {source,noisy,enhanced,direct};
names = ["Supplied example","Simulated low light","SID on simulated input","SID on supplied image"];
for k = 1:4
    nexttile; imshow(images{k}); title(names(k),'Color','k');
end
exportgraphics(gcf,fullfile(out,'comparison.png'),'Resolution',125,'BackgroundColor','w');
names = names';
means = cellfun(@(x)mean(im2gray(x),'all'),images)';
edgeEnergy = cellfun(@(x)mean(imgradient(im2gray(x)),'all'),images)';
summary = table(names,means,edgeEnergy,'VariableNames',{'Image','MeanLuminance','MeanGradient'});
disp(summary);
writetable(summary,fullfile(out,'summary.csv'));
end

function output = inferSid(net,rgb)
packed = repmat(im2gray(rgb),1,1,4);
prediction = squeeze(gather(extractdata(predict(net,dlarray(packed,'SSCB')))));
output = min(max(prediction,0),1);
end
