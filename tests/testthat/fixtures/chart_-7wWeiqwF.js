(function () {
  //Inject code v5.2

  var highcharts = document.createElement('script');
  var injectVersion = 6;
  var cdn = 'https://app.everviz.com/resources/highcharts/11.4.8/';
  var loaded = 0;  
  var encodedUrl = encodeURI('https://https://app.everviz.com//show/-7wWeiqwF');
  var chartCreated = false;
  var delayGen = 0;
  var scripts = [
    "highcharts.js",
    "modules/stock.js",
    "highcharts-more.js",
    "highcharts-3d.js",
    "modules/data.js",
    "modules/exporting.js",
    "modules/funnel.js",
    "modules/solid-gauge.js",
    "modules/export-data.js",
    "modules/accessibility.js"
  ];

  const inEmbedCode = window.location.pathname.indexOf('/embed/') > -1;
  const inEverviz = window.location.origin === 'https://app.everviz.com';
  const loadHighchartsModules = inEverviz && !inEmbedCode;

  var legacyElementClassName = 'highcharts--7wWeiqwF';
  var elementClassName = 'everviz--7wWeiqwF';
  var externalCSS = [
    "https://app.everviz.com/resources/css/highcharts-data-table.css"
  ];

  var extraScripts = [
  "https://app.everviz.com/resources/js/highcharts-scroll-animation.js",
  "https://app.everviz.com/resources/js/everviz-utils.js",
  "https://app.everviz.com/resources/js/highcharts-overrides.js",
  "https://app.everviz.com/resources/js/highcharts-resize.js",
  "https://app.everviz.com/resources/js/highcharts-parse-data.js",
  ];

  var options = {"chart":{"type":"column","polar":false,"height":511},"plotOptions":{"series":{"stacking":"normal","allowPointSelect":true,"states":{"select":{"color":"#EFFFEF","borderColor":"black","dashStyle":"dot"},"inactive":{"opacity":0.2}},"label":{"enabled":false},"marker":{"enabled":false},"lineWidth":3}},"yAxis":{"reversedStacks":false,"labels":{"format":"{value}"},"title":{"useHTML":true,"text":"<div>Number of suppliers</div>"},"type":"linear"},"title":{"align":"left","x":10,"useHTML":true,"text":"Number of active domestic suppliers by fuel type (GB)\n\n"},"subtitle":{"align":"left","x":10,"useHTML":true,"text":"\n"},"credits":{"href":"https://www.ofgem.gov.uk","position":{"x":-12,"y":-35},"style":{"fontSize":"14px","script":"super"},"text":"<br>","useHTML":true,"align":"left"},"lang":{"shortMonths":["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"],"weekdays":["Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"],"months":["January","February","March","April","May","June","July","August","September","October","November","December"],"numericSymbols":["k","M","G","T","P","E"]},"colors":["#e86e1e","#45286f","#e2c700","#cd1f45","#2363af","#51c1b5","#a1abb2","#9e712a","#0a4125","#a0b100","#000000","#9e712a","#51c1b5"],"legend":{"align":"center","verticalAlign":"bottom","itemMarginBottom":10,"x":0,"symbolRadius":2},"series":[{"turboThreshold":0,"type":"column","name":"% who are Detractors","data":[],"_colorIndex":0,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"% who are Passive","data":[],"_colorIndex":1,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"% who are Promoters","data":[],"_colorIndex":2,"_symbolIndex":0},{"turboThreshold":0,"type":"line","name":"Net Promoter Score","data":[],"_colorIndex":3,"_symbolIndex":0,"dashStyle":"ShortDot"}],"stockTools":{"gui":{"enabled":false}},"navigation":{"bindingsClassName":"tools-container","events":{}},"labels":{"items":[]},"pane":{"background":[]},"responsive":{"rules":[]},"exporting":{"scale":2,"url":"https://api.everviz.com/export","sourceWidth":null,"sourceHeight":null},"accessibility":{"description":"This chart is a breakdown of the prepayment price cap (GBP £)"},"caption":{"style":{"fontFamily":"Default","color":"#5c5656","fontSize":"14px","fontWeight":"normal","fontStyle":"normal","fill":"#666666","width":"1184px"},"align":"left","x":9,"y":1,"text":"<div>Information correct as of: October 2026</div>","useHTML":true},"tooltip":{"valueSuffix":"","shared":false},"annotations":[],"xAxis":{"type":"category","labels":{"format":"{value}"}},"data":{"csv":"\"Category\",\"Gas\",\"Electricity\",\"Gas and electricity\",\"Total\"\n\"Dec-04\",1,0,12,13\n\"Dec-05\",1,0,11,12\n\"Dec-06\",1,0,9,10\n\"Dec-07\",1,0,10,11\n\"Dec-08\",1,0,11,12\n\"Dec-09\",0,0,12,12\n\"Dec-10\",0,0,12,12\n\"Dec-11\",0,0,14,14\n\"Dec-12\",2,2,16,20\n\"Dec-13\",4,2,18,24\n\"Jun-14\",2,2,20,24\n\"Sep-14\",3,3,21,27\n\"Dec-14\",3,2,22,27\n\"Mar-15\",3,3,23,29\n\"Jun-15\",3,3,25,31\n\"Sep-15\",3,2,28,33\n\"Dec-15\",5,3,32,40\n\"Mar-16\",5,2,36,43\n\"Jun-16\",5,1,38,44\n\"Sep-16\",6,2,40,48\n\"Dec-16\",6,3,42,51\n\"Mar-17\",6,2,45,53\n\"Jun-17\",7,4,48,59\n\"Sep-17\",7,4,54,65\n\"Dec-17\",7,5,56,68\n\"Mar-18\",7,4,59,70\n\"Jun-18\",7,2,61,70\n\"Sep-18\",7,2,58,67\n\"Dec-18\",7,2,53,62\n\"Mar-19\",5,2,52,59\n\"Jun-19\",5,3,56,64\n\"Sep-19\",5,2,54,61\n\"Dec-19\",5,2,51,58\n\"Mar-20\",5,2,50,57\n\"Jun-20\",5,2,49,56\n\"Sep-20\",5,2,48,55\n\"Dec-20\",5,2,45,52\n\"Mar-21\",5,3,41,49\n\"Jun-21\",5,4,40,49\n\"Sep-21\",5,3,36,44\n\"Dec-21\",2,1,23,26\n\"Mar-22\",2,1,21,24\n\"Jun-22\",2,1,21,24\n\"Sep-22\",2,1,20,23\n\"Dec-22\",1,1,20,22\n\"Mar-23\",1,1,19,21\n\"Jun-23\",1,1,19,21\n\"Sep-23\",1,2,19,22\n\"Dec-23\",1,2,18,21\n\"Mar-24\",1,2,18,21\n\"Jun-24\",1,2,18,21\n\"Sep-24\",1,2,18,21\n\"Dec-24\",1,2,18,21\n\"Mar-25\",1,2,18,21\n\"Jun-25\",1,1,16,18\n\"Sep-25\",1,1,16,18\n\"Dec-25\",0,1,16,17\n\"Mar-26\",0,1,16,17\n\"Jun-26\",0,1,16,17","seriesMapping":[{"x":0,"y":1,"category":0,"gas":1,"electricity":2,"gas_and_electricity":3,"total":4},{"x":0,"y":2,"category":0,"gas":1,"electricity":2,"gas_and_electricity":3,"total":4},{"x":0,"y":3,"category":0,"gas":1,"electricity":2,"gas_and_electricity":3,"total":4},{"x":0,"y":4,"category":0,"gas":1,"electricity":2,"gas_and_electricity":3,"total":4}],"itemDelimiter":",","decimalPoint":".","columnTypes":["string","number","number","number","number"],"assignDataFields":[{"labels":"A","values":"B"},{"labels":"A","values":"C"},{"labels":"A","values":"D"},{"labels":"A","values":"E"}]}};
  var optionsStub;
  
  var templateDataSettings = {};

  var pluginCode = {};;

  function isScriptAlreadyIncluded(src){

    var scripts = document.getElementsByTagName("script");
    for (var i = 0; i < scripts.length; i++) {
      if (scripts[i].hasAttribute('src')) {
        const scriptTag = scripts[i].getAttribute('src') || '';
        if ((scriptTag.indexOf(src) >= 0) || 
            (scriptTag.indexOf('highcharts.src.js') > -1 && src === 'highcharts.js') ||
            ((scriptTag.indexOf('stock/highstock.js') > -1) && src === 'modules/highstock.js') ||
             (loadHighchartsModules && src === 'highcharts.js')) {
          return true;
        }
      }
    }
    return false;
  }

  function loadCSS() {
    var cssLength = externalCSS.length;
    for(var i=0; i < cssLength; i++) {
      var css = document.createElement('link');
      css.rel  = 'stylesheet';
      css.type = "text/css";
      css.href = externalCSS[i];
      document.body.appendChild(css);
    }
  }

  function allScriptsIncluded(){
    var allScripts = scripts.concat(extraScripts);
    var haveAllScriptsBeenIncluded = true;
    var scriptsToUse = document.getElementsByTagName("script");
    for(var n=0;n<allScripts.length;n++) {
      if (!isScriptAlreadyIncluded(allScripts[n], scriptsToUse)) {
        haveAllScriptsBeenIncluded = false;
        break;
      }
    }
    return haveAllScriptsBeenIncluded;
  }

  function modifyOptions(){
    if (options.data && !options.data.complete) {
      options.data.complete = function(chartOptions) {
        const keys = Object.keys(templateDataSettings || {});
        keys.forEach(function(key) {
          const serie = chartOptions.series[key];
          (serie.data || []).forEach(function(d, i) {
            if (templateDataSettings[key].data && templateDataSettings[key].data[i]) {
              window["everviz"].merge(d, templateDataSettings[key].data[i]);
            }
          })
        })

        if (options && options.chart && options.chart.type === 'packedbubble') {
          chartOptions.series.forEach((series) => {
            series.data = series.data.filter((point) => point.value);
          });
        }

        return chartOptions;
      }
    }
    
    optionsStub = window["everviz"].createStub(options);
    window["everviz"].merge(options, pluginCode);
    if ('Chart' === 'Map') window["everviz"].modifyMapType(options);
  }

  function createChart() {
    if(chartCreated) return;

    var hasProj4 = extraScripts.indexOf('https://cdnjs.cloudflare.com/ajax/libs/proj4js/2.3.6/proj4.js') > -1;

    if (!allScriptsIncluded() || 
      (hasProj4 && !window.proj4) || 
      !window["everviz"].merge ||
      !window["everviz"].createStub) {
      setTimeout(createChart, 200);
      return;
    }  

    modifyOptions();

    if (hasProj4) delayGen = 100;

    if (typeof window['Highcharts'] !== 'undefined') {
      
    if (window['everviz'] && window['everviz'].tooltipFormatter && 
        options.everviz && options.everviz.tooltip){
      if (!options.tooltip) options.tooltip = {};
      options.tooltip.formatter = window['everviz'].tooltipFormatter;
    }


    if (options.yAxis && options.yAxis.length === 1) options.yAxis = options.yAxis[0];
    if (options.xAxis && options.xAxis.length === 1) options.xAxis = options.xAxis[0];
    if (options.zAxis && options.zAxis.length === 1) options.zAxis = options.zAxis[0];

    /*
// Sample of extending options:
Highcharts.merge(true, options, {
    chart: {
        backgroundColor: "#bada55"
    },
    plotOptions: {
        series: {
            cursor: "pointer",
            events: {
                click: function(event) {
                    alert(this.name + " clicked\n" +
                          "Alt: " + event.altKey + "\n" +
                          "Control: " + event.ctrlKey + "\n" +
                          "Shift: " + event.shiftKey + "\n");
                }
            }
        }
    }
});
*/


      if (options && (options.lang || options.global)) {
        Highcharts.setOptions({
          global: options.global || {},
          lang: options.lang || {}
        });
      }

      if (Highcharts.Annotation) {
        Highcharts.Annotation.ControlPoint.prototype.redraw = function (animation) {
          this.graphic[animation ? 'animate' : 'attr'](
              this.options.positioner ? this.options.positioner.call(this, this.target) : null
          );
        };
      }

      chartCreated = true;
      window.HighchartsCloud.hasLoaded = true; 
      setTimeout(function(){
          if (window["everviz"] && window["everviz"].pendingAnim) {
            //TODO: change to using classes instead.
            //Bit of work to do there due to backward compatibility
            const elements = document.querySelectorAll(
              '#' + elementClassName + 
              ', #' + legacyElementClassName
            );
            const elementsArray = Array.prototype.slice.call(elements);
            elementsArray.forEach(function(element, elementIndex) {

              window["everviz"].updateRenderTo(optionsStub, element);
              const stubbedChart = new Highcharts.Chart(optionsStub);
              

              window["everviz"].pendingAnim({
                id: element.id + '-' + elementIndex, 
                loaded: false,
                options: options,
                appear:function(){
                  window.everviz.disconnectResizeObserver(stubbedChart);
                  window["everviz"].updateRenderTo(options, element);
                  new Highcharts.Chart(options);

                },
                element: element
              });
            });

          } else {
            const element = document.querySelector('#' + legacyElementClassName);

            if (element) new Highcharts.Chart(legacyElementClassName, options)
            else new Highcharts.Chart(elementClassName, options) 

            
          }
      }, delayGen);
    }
  }

  function check(scripts, cb) {
    if (loaded === scripts.length) {
      if (cb) {
        cb();
      } else {


        //Create first project
        if (!window.HighchartsCloud.versions ||
           (window.HighchartsCloud.versions && window.HighchartsCloud.versions.length !== window.HighchartsCloud.ondone.length)) {
             
          for (var i = 0; i < window.HighchartsCloud.ondone.length; i++) {
            try {
              window.HighchartsCloud.ondone[i]();
            } catch(e) {
              console.error(e);
            }
          }
        } else {
          if (window.HighchartsCloud.stack.length) {
            window.HighchartsCloud.stack[0]();
            window.HighchartsCloud.stack.shift();
            const shouldRenderNextChart = window.HighchartsCloud.stack.length > 0;
            if (shouldRenderNextChart) {
              window.HighchartsCloud.stack[0](true);
            }
          }
        }
        
      }
    }
  }

  function loadScript(s, scripts, cb) {
    if (!s) next();
    
    function next() {
      ++loaded;
      if (loaded < scripts.length) {
        loadScript(scripts[loaded], scripts, cb);
      }
      check(scripts, cb);
    }

    if (isScriptAlreadyIncluded(s)) {
      return next();
    }

    var n = document.createElement('script');

    n.onload = function () {
      next();
    };

    if (s.indexOf('http') >= 0) {
      n.src = s;
    } else {
      n.src = cdn + s;
    }
    document.body.appendChild(n);
  }

  function loadExtraScripts(){
    if (extraScripts.length > 0) {
      loaded = 0;
      loadScript(extraScripts[0], extraScripts);
    } else {
      check(scripts);
    }
  }

  function loadExtraScriptsAndMakeChart(isUsingStack){
    loaded = 0;
    loadCSS();
    if (extraScripts.length > 0) {
      if (isUsingStack) {
        window.HighchartsCloud.stack[0] = createChart;
        loadScript(extraScripts[0], extraScripts);
      }
      else loadScript(extraScripts[0], extraScripts, createChart);
    } else {
      check(extraScripts);
    }
  }

  function getAllScripts(){
    var evervizScripts = [];
    var allScripts = scripts.map(function(script) {
      return 'highcharts/'+ script.replace('highcharts/highcharts.js', 'highcharts.js').replace('.js', '');
    }).concat(
      extraScripts.map(function(script) {
        if (script.indexOf('https://app.everviz.com/resources/highcharts/11.4.8/') > -1) {
          return 'highcharts/'+ script.replace('https://app.everviz.com/resources/highcharts/11.4.8/', '').replace('.js', '');
        } else if (script.indexOf('https://app.everviz.com/') > -1) {
          evervizScripts.push(script);
          return null;
        } else return script;
      }).filter(function(s) {
        return s !== null;
      })
    );

    allScripts.forEach(function(script) {
      if (window.HighchartsCloud.allScripts)
        window.HighchartsCloud.allScripts[script] = 1
    });

    return {
      allHighchartsScripts: allScripts,
      evervizScripts: evervizScripts
    }
  }

  function loadRequireJSScript(){
    require.config({
      packages: [{
        name: 'highcharts',
        main: 'highcharts'
      }],
      paths: {
        'highcharts': 'https://app.everviz.com/resources/highcharts/11.4.8'
      }
    });

    const allScripts = getAllScripts();

    require(
      allScripts.allHighchartsScripts,
      function (Highcharts) {
        //Attach highcharts to the window for use in the everviz scripts
        window.Highcharts = Highcharts;
        if (allScripts && allScripts.evervizScripts.length) {
          require(allScripts.evervizScripts, function(){
            createChart();
            loadCSS();
          })
        } else {
          createChart();
          loadCSS();
        }
      }
    );
  }

  function loadInitialScript(){
    if (window['require'] && typeof require === "function" && typeof require.specified === "function") {
      loadRequireJSScript();
    } else {
      getAllScripts()
      loadScript(scripts[0], scripts, loadExtraScripts);
      loadCSS();
    }
  }

  if (typeof window['HighchartsCloud'] === 'undefined') {
    window.HighchartsCloud = {
      ondone: [createChart],
      stack: [createChart],
      hasWrapped: false,
      hasLoaded: false,
      externalCSS: externalCSS,
      versions: [injectVersion],
      types: ['chart'],
      allScripts: {},
      projectUUIDs: {'-7wWeiqwF': 1},
    };

    loadInitialScript();

  } else {
    if (window.HighchartsCloud.externalCSS) window.HighchartsCloud.externalCSS.push(externalCSS);
    if (!window.HighchartsCloud.hasLoaded) {
      if (!window.HighchartsCloud.projectUUIDs) window.HighchartsCloud.projectUUIDs = {};

      if (!window.HighchartsCloud.projectUUIDs['-7wWeiqwF']) {

        window.HighchartsCloud.projectUUIDs['-7wWeiqwF'] = 1;
        window.HighchartsCloud.ondone.push(loadExtraScriptsAndMakeChart);
        if (window.HighchartsCloud.stack) {
          window.HighchartsCloud.stack.push(loadExtraScriptsAndMakeChart);
          window.HighchartsCloud.versions.push(injectVersion);
          window.HighchartsCloud.types.push('chart');
        }

      }
      if (window['require'] && typeof require === "function" && typeof require.specified === "function") {
        getAllScripts()
        loadRequireJSScript();
      }
    }
    else {
      if (window['require'] && typeof require === "function" && typeof require.specified === "function") {
        loadRequireJSScript();
      } else {
        getAllScripts()
        loadExtraScriptsAndMakeChart();
      }
    }
  }

}());
