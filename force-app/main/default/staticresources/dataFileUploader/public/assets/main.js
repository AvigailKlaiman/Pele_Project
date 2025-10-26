//@ts-check
(function () {
  // @ts-ignore
  var XLSX = window.XLSX;
  // console.log(XLSX);

  var messageTypes = {
    fileSelected: 'fileSelected',
    parseSelectedFile: 'parseSelectedFile',
    fileParsed: 'fileParsed',
    startRead: 'startRead',
    stopRead: 'stopRead',
    error: 'error',
    triggerInputClick: 'triggerInputClick'
  };

  /**
   * @type {File}
   */
  var selectedFile = null;

  /**
   * @type {HTMLInputElement}
   */
  var fileInput = document.querySelector('#fileInput');

  function test() {
    // console.log(window.location);
    // var params = parseQueryParams(window.location.search);
    // console.log('params', params);
  }

  /**
   *
   * @param {string} search
   */
  function parseQueryParams(search) {
    const hashes = search.slice(search.indexOf('?') + 1).split('&');
    const params = {};
    hashes.forEach((hash) => {
      const [key, val] = hash.split('=');
      params[key] = decodeURIComponent(val);
    });
    return params;
  }

  /**
   *
   * @param {*} event
   */
  function messageHandler(event) {
    const data = event.data;
    if (typeof data !== 'string') {
      return;
    }
    const messageData = parseMessageData(data);
    if (!messageData) {
      return;
    }
    switch (messageData.type) {
      case messageTypes.triggerInputClick: {
        triggerInputClick();
        break;
      }
      case messageTypes.parseSelectedFile: {
        parseSelectedFile();
        break;
      }

      default: {
        /*  */
      }
    }
  }

  /**
   *
   * @param {string} serializedData
   */
  function parseMessageData(serializedData) {
    try {
      const parsedData = JSON.parse(serializedData);
      if (typeof parsedData !== 'object') {
        return null;
      }

      const { message } = parsedData;
      return message;
    } catch (err) {
      console.log(err);
      return null;
    }
  }

  /**
   *
   * @param {*} message
   */
  function postMessage(message) {
    // @ts-ignore
    var iframeKey = getIframeKey();

    window.parent.postMessage(
      JSON.stringify({ iframeKey: iframeKey, message: message }),
      '*'
    );
  }

  function getIframeKey() {
    // @ts-ignore
    return window.frameElement.dataset.iframeKey;
  }

  function triggerInputClick() {
    fileInput.value = '';
    selectedFile = null;
    fileInput.click();
  }

  function parseSelectedFile() {
    var file = selectedFile;
    var reader = new FileReader();

    reader.onerror = (event) => {
      const error = event.target.error;
      postMessage({ type: messageTypes.error, data: error });
    };

    reader.onload = (event) => {
      /* read workbook */
      var base64 = /**@type {string} */ (event.target.result);
      var base64Data = base64.replace(/^.+;base64,/, '');
      var workBook = XLSX.read(base64Data, {
        type: 'base64',
        cellText: false,
        cellDates: true
      });
      /* grab first sheet */
      var workSheetName = workBook.SheetNames[0];
      var workSheet = workBook.Sheets[workSheetName];
      
      /* grab first row and generate column headers */
      var aoa = XLSX.utils.sheet_to_json(workSheet, {
        header: 1,
        raw: false,
        dateNF: 'dd/mm/yyyy',
        blankrows: false
      });

      var fileData = {
        name: file.name,
        size: file.size,
        type: file.type,
        base64: base64Data,
        data: {
          workBook: workBook,
          aoa: aoa
        }
      };
      postMessage({ type: messageTypes.fileParsed, data: fileData });
    };
    reader.readAsDataURL(file);
  }

  fileInput.addEventListener('change', (event) => {
    var target = event.target;
    // @ts-ignore
    var file = target.files[0];
    if (!file) {
      selectedFile = null;
      return;
    }

    selectedFile = file;

    var fileData = {
      name: file.name,
      size: file.size,
      type: file.type
    };

    postMessage({ type: messageTypes.fileSelected, data: fileData });
  });

  window.addEventListener('message', messageHandler);

  test();
})();
