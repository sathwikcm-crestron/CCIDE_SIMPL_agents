/**
 * Gets element from XPath
 * @param {String} path The XPath to find within the document
 * @param {Document} doc The document to search in
 * @returns {Element|null} The found DOM element or null
 */
function getElementByXpath(path, doc = document) {
    try {
        path = path.replace("xpath=", '');
        return doc.evaluate(path, doc, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue;
    } catch (error) {
        console.error("Invalid XPath:", path, error);
        return null;
    }
}

/**
 * Simulated dataTransfer object for drag-and-drop
 */
const dataTransfer = {
    dropEffect: '',
    effectAllowed: 'all',
    files: [],
    items: [],
    types: [],
    setData(format, data) {
        this.items.push({ format, data });
        this.types.push(format);
        console.log(`Data set for format ${format}: ${data}`);
    },
    getData(format) {
        console.log(`Data requested for format ${format}`);
        const item = this.items.find(item => item.format === format);
        return item ? item.data : null;
    },
    clearData(format) {
        if (format) {
            this.items = this.items.filter(item => item.format !== format);
            this.types = this.types.filter(type => type !== format);
        } else {
            this.items = [];
            this.types = [];
        }
    }
};

/**
 * Emits a mouse event on a target element
 * @param {String} eventType The type of mouse event
 * @param {Element} target The target DOM element
 */
function emit(eventType, target) {
    if (!target) {
        console.warn(`Cannot emit ${eventType}: target is null`);
        return;
    }
    const event = new Event(eventType, { bubbles: true, cancelable: true });
    event.dataTransfer = dataTransfer;
    target.dispatchEvent(event);
    console.log(`Event '${eventType}' emitted on`, target);
}

/**
 * Checks background color of an element after a delay
 * @param {Element} element The DOM element
 * @param {Number} delay Delay in milliseconds
 * @returns {Promise<String>} Background color string
 */
function checkBackgroundColor(element, delay = 0) {
    return new Promise(resolve => {
        setTimeout(() => {
            const color = window.getComputedStyle(element).backgroundColor;
            console.log("Background color:", color);
            resolve(color);
        }, delay);
    });
}

/**
 * Performs drag-and-drop simulation with color validation
 * @param {String} srcXPath XPath of the source element
 * @param {String} tgtXPath XPath of the target element
 * @returns {Promise<Boolean>} True if drop was successful
 */
async function DragNDropColor(srcXPath, tgtXPath) {
    const src = getElementByXpath(srcXPath);
    const tgt = getElementByXpath(tgtXPath);

    if (!src || !tgt) {
        console.error("Source or target element not found.");
        return false;
    }

    const canDropColor = "rgb(222, 242, 238)";
    const cantDropColor = "rgba(253, 6, 6, 0.118)";

    dataTransfer.clearData();
    dataTransfer.setData('application/json', JSON.stringify({ key: 'value' }));

    emit('dragstart', src);
    emit('dragenter', tgt);
    emit('dragover', tgt);

    const jsonData = dataTransfer.getData('application/json');
    try {
        const parsed = JSON.parse(jsonData);
        console.log("Parsed JSON:", parsed);
    } catch (err) {
        console.error("Failed to parse JSON:", err);
        return false;
    }

    const bgColor = await checkBackgroundColor(tgt, 500);

    if (bgColor === canDropColor) {
        emit('drop', tgt);
        emit('dragend', src);
        console.log("Drop successful.");
        return true;
    } else if (bgColor === cantDropColor) {
        console.warn("Cannot drop: invalid background color.");
        return false;
    } else {
        console.warn("Unexpected background color:", bgColor);
        return false;
    }
}






// /**
//  * Gets element from xpath
//  * @param {String} path The xPath to find within the document
//  * @param {Object} doc The document to find the node within
//  * @returns {Object} the node value returned by the document
//  */
// function getElementByXpath(path, doc = document) {
//     path = path.replace("xpath=", '');
//     return doc.evaluate(path, doc, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue;
// }

// /**
//  * @param {Object} dataTransfer Used to hold the data that is being dragged during a drag and drop operation
//  */
// var dataTransfer = {
//     dropEffect: '',
//     effectAllowed: 'all',
//     files: [],
//     items: [],
//     types: [],
//     setData: function(format, data) {
//         this.items.push({ format: format, data: data });
//         this.types.push(format);
//         console.log(`Data set for format ${format}: ${data}`);
//     },
//     getData: function(format) {
//         console.log(`Data requested for format ${format}`);
//         const item = this.items.find(item => item.format === format);
//         return item ? item.data : null;
//     },
//     clearData: function(format) {}
// };

// /**
//  * Performs emitting an event to simulate mouse action
//  * @param {String} event The mouse event action to simulate
//  * @param {String} target The xpath of the target component
//  * @param {Integer} left The additional left offset position of target
//  * @param {Integer} top The additional top offset position of target
//  */
// var emit = function(event, target) {
//     var evt = new Event(event, { "bubbles": true, "cancelable": false });
//     evt.dataTransfer = dataTransfer;
//     target.dispatchEvent(evt);
//     console.log(`Event ${event} emitted on target ${target}`);
// };

// /**
//  * Performs a drag and drop into an iFrame of a source element
//  * @param {String} src The xpath of the source component to drag
//  * @param {String} tgt The xpath of the target component to drop onto
//  * @param {Integer} left The additional left position to drop onto target to
//  * @param {Integer} top The additional top position to drop onto target to
//  * @param {String} srcInFrame True or False, indicating if source element is also within iFrame
//  * @returns {Boolean} True or False, indicating success of the drag and drop action
//  */
// var DragNDropColor = async  (src, tgt) =>{
//     src = getElementByXpath(src);
//     tgt = getElementByXpath(tgt);
//     let canDropColor= "rgb(222, 242, 238)"
//     let cantDropColor= "rgba(253, 6, 6, 0.118)"
//     // Set JSON data before starting the drag
//     dataTransfer.setData('application/json', JSON.stringify({ key: 'value' }));

//     emit('dragstart', src);
//     emit('dragenter', tgt);
//     emit('dragover', tgt);
//     var jsonData = dataTransfer.getData('application/json');
//     if (jsonData) {
//         try {
//             const data = JSON.parse(jsonData);
//             console.log('Parsed JSON data:', data);
//         } catch (error) {
//             console.error('Error parsing JSON:', error);
//             alert('Failed to parse JSON data.');
//         }
//     } else {
//         console.warn('No JSON data found in dataTransfer.');
//     }

//     const bgColor= await CheckBackGroundColor(tgt, 2000);
//     if(bgColor==canDropColor){
//          emit('drop', tgt);
//          emit('dragend', src);
//          return true;
//     }else if(bgColor==cantDropColor){
//          console.warn("cant drop");
//          return false;
//     }
//     return  true;

// };

//  let  CheckBackGroundColor = async (xpath,delay=0)=>{
//     if(delay>0){
//         await new Promise(resolve=>setTimeout(resolve,delay));
//     }
//     let bg_color=window.getComputedStyle(xpath).backgroundColor;
//     return  bg_color;
  
// }



    









