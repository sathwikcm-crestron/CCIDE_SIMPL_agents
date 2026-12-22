

let getBackGroundColor=()=>{
    let element=document.querySelector('.project-explorer-container[b-12uxb63tsx] .k-treeview-leaf.k-selected ');
    let background=getComputedStyle(element).backgroundColor;
    console.log('Background-color:',background);
}

setInterval(getBackGroundColor,20000);