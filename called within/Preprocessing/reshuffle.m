function data = reshuffle(data)

indi = randi(numel(data), size(data));
data = data(indi);

end
