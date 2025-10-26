//@ts-check
import Id from '@salesforce/user/Id';
// @ts-ignore
import isGuest from '@salesforce/user/isGuest';

class CurrentUserService {
  getId() {
    return Id;
  }

  isGuest() {
    return isGuest;
  }
}

export const currentUserService = new CurrentUserService();