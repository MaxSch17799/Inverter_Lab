function data = pe2_load_dataset(measurementRoot, folderId)
%PE2_LOAD_DATASET Load all CH*.CSV files from one ALLxxxx folder.

folderPath = fullfile(measurementRoot, folderId);
csvFiles = dir(fullfile(folderPath, "*.CSV"));

data = struct();
data.folder_id = folderId;
data.folder_path = folderPath;

for k = 1:numel(csvFiles)
    name = csvFiles(k).name;
    [time, waveform, meta] = pe2_importwaveform(fullfile(folderPath, name), 1);
    channelToken = regexp(name, "CH\d+", "match", "once");
    if isempty(channelToken)
        continue
    end
    fieldName = lower(char(channelToken));
    data.time = time;
    data.(fieldName) = waveform;
    data.([fieldName '_meta']) = meta;
end
end
