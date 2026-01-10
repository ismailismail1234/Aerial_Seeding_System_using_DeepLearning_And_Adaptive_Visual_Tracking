function soil_type = classifySoil(img, trainedNet)
% Classify soil type using pretrained CNN

inputSize = trainedNet.Layers(1).InputSize;
img_resized = imresize(img, inputSize(1:2));

predictedLabel = classify(trainedNet, img_resized);

soil_type = string(predictedLabel);
end
