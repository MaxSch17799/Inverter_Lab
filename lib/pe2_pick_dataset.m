function datasetId = pe2_pick_dataset(allowedIds, dialogTitle)
%PE2_PICK_DATASET Let the user choose one dataset from a list.

catalog = pe2_dataset_catalog();

if nargin < 1 || isempty(allowedIds)
    labels = {catalog.label};
    ids = {catalog.id};
else
    mask = ismember({catalog.id}, cellstr(allowedIds));
    labels = {catalog(mask).label};
    ids = {catalog(mask).id};
end

if nargin < 2 || strlength(dialogTitle) == 0
    dialogTitle = "Choose a dataset";
end

[idx, ok] = listdlg( ...
    'PromptString', char(dialogTitle), ...
    'ListString', labels, ...
    'SelectionMode', 'single', ...
    'ListSize', [440 340]);

if ~ok
    datasetId = "";
    return
end

datasetId = string(ids{idx});
end
