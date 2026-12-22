// Function to scroll to an element using XPath
function scrollToElementByXPath(xpath) {
    var element = document.evaluate(xpath, document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue;
    if (element) {
        element.scrollIntoView({ behavior: 'smooth' });
    } else {
        console.error('Element not found for XPath:', xpath);
    }
}

// Example usage


