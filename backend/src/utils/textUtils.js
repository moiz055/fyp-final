function toSafeString(value) {
  if (typeof value === "string") {
    return value;
  }
  if (value === null || value === undefined) {
    return "";
  }
  return String(value);
}

function normalizeWhitespace(text) {
  return text.replace(/\s+/g, " ").trim();
}

function sanitizeText(value, maxLength = 6000) {
  const normalized = normalizeWhitespace(toSafeString(value));
  if (!maxLength || normalized.length <= maxLength) {
    return normalized;
  }
  return normalized.slice(0, maxLength);
}

function truncateText(value, maxLength = 3500) {
  const text = toSafeString(value);
  if (text.length <= maxLength) {
    return text;
  }
  return text.slice(0, maxLength);
}

function isBlank(value) {
  return sanitizeText(value, 10000).length === 0;
}

module.exports = {
  sanitizeText,
  truncateText,
  isBlank
};
