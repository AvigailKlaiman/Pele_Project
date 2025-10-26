import { EventEmitter } from './classUtils/EventEmitter';
import { ClassSet } from './classUtils/ClassSet';
import { TippyGroup } from './classUtils/TippyGroup';

class ClassUtils {
  EventEmitter = EventEmitter;
  ClassSet = ClassSet;
  TippyGroup = TippyGroup;
}

export const classUtils = new ClassUtils();