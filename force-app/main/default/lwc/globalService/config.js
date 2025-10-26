const isCommunity = /\/s\//.test(window.location.href);
const sldsResourcePrefix = isCommunity
  ? window.location.pathname.match(/(.*)\/s\//i)[1]
  : window.location.origin;
const sldsIconsPath = `${sldsResourcePrefix}/_slds/icons`;

// const RESOURCE_URL = APP_URL.match(/.*\/resource/i)[0];
const RESOURCE_URL = '';

export const config = {
  isCommunity,
  sldsResourcePrefix,
  sldsIconsPath,
  sldsIconSprites: {
    utility: `${sldsIconsPath}/utility-sprite/svg/symbols.svg`
  },
  resourceUrl: RESOURCE_URL,
  defaultImages: {}
};