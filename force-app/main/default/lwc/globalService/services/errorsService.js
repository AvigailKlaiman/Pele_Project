//@ts-check
import { utils } from '../utils';
import { Modes, Variants } from './toastService';
import { labels } from '../labels';

class ErrorsService {
  /**
   *
   * @param {*} err
   */
  buildServerErrorsArray(err) {
    var errors = [];
    if (Array.isArray(err)) {
      errors = err.map((item) => {
        return item.message || JSON.stringify(item);
      });
    } else if (typeof err === 'object') {
      if (err.responseObj) {
        if (typeof err.responseObj === 'string') {
          errors.push(err.responseObj);
        } else {
          errors = errors.concat(this.buildServerErrorsArray(err.responseObj));
        }
      } else if (err.message) {
        try {
          const parsedErr = JSON.parse(err.message);
          errors = errors.concat(this.buildServerErrorsArray(parsedErr));
        } catch (parseErr) {
          errors = [err.message];
          if (Array.isArray(err.details)) {
            errors = errors.concat(this.buildServerErrorsArray(err.details));
          }
        }
      } else if (err.body && err.body) {
        errors = this.buildServerErrorsArray(err.body);
      } else {
        errors = [JSON.stringify(err)];
      }
    } else {
      errors = [err];
    }
    errors = errors.filter((item) => !!item);
    return errors.length > 0 ? errors : null;
  }

  /**
   *
   * @param {*} err
   */
  buildServerErrorsString(err) {
    return this.buildServerErrorsArray(err).join(', ');
  }

  /**
   *
   * @param {*} err
   * @returns {boolean}
   */
  checkUnexpectedError(err) {
    return err.message === 'UnexpectedException';
  }
  /**
   *
   * @param {string} templateText
   * @param {string} linkUrl
   * @param {string} linkLabel
   * @returns {string}
   */
  formatUnexpectedErrorTemplate(templateText, linkUrl, linkLabel) {
    console.log("globalService/errorService/formatUnexpectedErrorTemplate ==> templateText:",templateText,"linkUrl",linkUrl,"linkLabel",linkLabel);
    const linkHtml = `<a class="unexpected-error-link" href="${linkUrl}" target="_blank">${linkLabel}</a>`;
    return utils.formatTemplateTextWithNamedParams(templateText, {
      link: linkHtml
    });
  }

  /**
   *
   * @param {string} unexpectedErrorText
   * @param {string} unexpectedErrorLink
   */
  configUnexpectedErrorToast(
    unexpectedErrorText = '',
    unexpectedErrorLink = ''
  ) {
    return {
      variant: Variants.error,
      title: labels.Error,
      mode: Modes.sticky,
      message: unexpectedErrorText,
      messageData: [
        {
          url: unexpectedErrorLink,
          label: labels.Link
        }
      ]
    };
  }
}

export const errorsService = new ErrorsService();