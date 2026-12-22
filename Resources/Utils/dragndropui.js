/**
 * Loads the iFrame needed for operation
 * @returns {Object} the iFrame document
 */
function loadFrame() {
    var iframe = document.querySelector("iframe");

    iframe.contentWindow.onload = function(){
        alert("I am loaded");
    };
    return iframe.contentDocument;
}

/**
 * Performs emitting an event to simulate mouse action
 * @param {String} path The xPath to find within the document
 * @param {Object} doc The document to find the node within
 * @returns {Object} the node value returned by the document
 */
function getElementByXpath (path, doc=document) {
    try {
        const normalizedPath = String(path).replace("xpath=", '');
        return doc.evaluate(normalizedPath, doc, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue;
    } catch (error) {
        console.error(`PRODUCT_ISSUE_DRAGDROP_UI: Invalid XPath '${path}'.`, error);
        return null;
    }
}

/**
 * @param {Object} dataTransfer Used to hold the data that is being dragged during a drag and drop operation
 */
var dataTransfer=
                {
                    dropEffect:'',
                    effectAllowed:'all',
                    files:[],
                    items:{},
                    types:[],
                    setData:function(format,data)
                    {
                        this.items[format]=data;
                        this.types.push(format);
                    },
                    setDragImage:function(){},
                    getData:function(format)
                    {
                        return this.items[format];
                    },
                    clearData:function(format){
                        if(!format){
                            this.items = {};
                            this.types = [];
                            return;
                        }
                        delete this.items[format];
                        this.types = this.types.filter(type => type !== format);
                    }
                };

/**
 * Performs emitting an event to simulate mouse action
 * @param {String} event The mouse event action to simulate
 * @param {String} target The xpath of the target component
 * @param {Integer} left The additional left offset position of target
 * @param {Integer} top The additional top offset position of target
 */
var emit=function(event,target, left=0, top=0)
                {
                    if(!target){
                        console.error(`PRODUCT_ISSUE_DRAGDROP_UI: Cannot emit '${event}' because target element is null.`);
                        return false;
                    }
                    var evt= new Event (event, {"bubbles":true, "cancelable":false});
                    evt.dataTransfer=dataTransfer;
                    evt.clientX = target.style.left + left;
                    evt.clientY = target.style.top + top;
                    target.dispatchEvent(evt);
                    return true;
                };

/**
 * Performs a drag and drop into an iFrame of a source element
 * @param {String} src The xpath of the source component to drag
 * @param {String} tgt The xpath of the target component to drop onto
 * @param {Integer} left The additional left position to drop onto target to
 * @param {Integer} top The additional top position to drop onto target to
 * @param {String} srcInFrame True or False, indicating if source element is also within iFrame
 * @returns {Boolean} True or False, indicating success of the drag and drop action
 */
var DragNDrop=function(src, tgt, left, top, srcInFrame="False") {
    const srcPath = src;
    const tgtPath = tgt;

    var iframe = loadFrame();

    if(srcInFrame == "True"){
        src = getElementByXpath(src, iframe);
    }
    else{
        src = getElementByXpath(src);
    }
    tgt = getElementByXpath(tgt, iframe);

    if(!src){
        console.error(`PRODUCT_ISSUE_DRAGDROP_UI: Source element not found for XPath: ${srcPath}`);
        return false;
    }
    if(!tgt){
        console.error(`PRODUCT_ISSUE_DRAGDROP_UI: Target element not found for XPath: ${tgtPath}`);
        return false;
    }

    if(!emit('dragstart',src)) return false;
    if(!emit('dragenter',tgt, left, top)) return false;
    if(!emit('dragover',tgt, left, top)) return false;
    if(!emit('drop',tgt, left, top)) return false;
    if(!emit('dragend',src)) return false;
    return true;
}
