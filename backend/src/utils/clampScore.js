function clampScore(value, min = 0, max = 100) {
  const numeric = Number(value);
  if (!Number.isFinite(numeric)) {
    return min;
  }
  if (numeric < min) {
    return min;
  }
  if (numeric > max) {
    return max;
  }
  return numeric;
}

function clampUnit(value) {
  return clampScore(value, 0, 1);
}

module.exports = {
  clampScore,
  clampUnit
};
