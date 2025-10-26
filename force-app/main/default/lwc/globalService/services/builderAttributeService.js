import { utils } from '../utils';

class BuilderAttributeService {
  state = {};
  dynamicId = 0;

  setAttributes(namespace, attributes) {
    let namespaceId = `${namespace}`;
    if (this.state[namespace]) {
      this.dynamicId += 1;
      namespaceId = `${namespace}__${this.dynamicId}`;
    }

    this.state[namespaceId] = JSON.stringify(attributes);
    return {
      namespaceId,
      get: () => this.getAttributes(namespaceId),
      clear: () => {
        this.removeAttributes(namespaceId);
      }
    };
  }

  getAttributes(namespaceId) {
    return JSON.parse(this.state[namespaceId] || null);
  }
  removeAttributes(namespaceId) {
    delete this.state[namespaceId];
  }

  buildAttributesFromFields(cmp, fields = [], fromLwc = false) {
    const attributes = fields.reduce((acc, field) => {
      acc[field] = fromLwc ? cmp[field] : utils.attribute(cmp, field);
      return acc;
    }, {});
    return attributes;
  }
}

export const builderAttributeService = new BuilderAttributeService();