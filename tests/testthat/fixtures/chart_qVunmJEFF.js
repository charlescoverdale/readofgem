(function () {
  //Inject code v5.2

  var highcharts = document.createElement('script');
  var injectVersion = 6;
  var cdn = 'https://app.everviz.com/resources/highcharts/11.4.8/';
  var loaded = 0;  
  var encodedUrl = encodeURI('https://https://app.everviz.com//show/qVunmJEFF');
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

  var legacyElementClassName = 'highcharts-qVunmJEFF';
  var elementClassName = 'everviz-qVunmJEFF';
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

  var options = {"chart":{"type":"column","polar":false},"title":{"align":"left","x":10,"useHTML":true,"text":"Total accredited capacity by technology type since 2007 (MW)\n\n"},"subtitle":{"align":"left","x":10},"plotOptions":{"series":{"allowPointSelect":true,"states":{"select":{"color":"#EFFFEF","borderColor":"black","dashStyle":"dot"}},"label":{"enabled":false},"marker":{"enabled":false},"lineWidth":3}},"credits":{"href":"https://www.ofgem.gov.uk","position":{"x":-12,"y":-35},"style":{"fontSize":"14px"},"text":"Source: Internal 'Renewables and CHP' Register"},"lang":{"shortMonths":["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"],"weekdays":["Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"],"months":["January","February","March","April","May","June","July","August","September","October","November","December"],"numericSymbols":["k","M","G","T","P","E"]},"colors":["#e86e1e","#45286f","#e2c700","#cd1f45","#2363af","#51c1b5","#a1abb2","#9e712a","#0a4125","#a0b100","#000000"],"legend":{"align":"center","verticalAlign":"bottom","itemMarginBottom":10,"x":0,"symbolRadius":2},"series":[{"turboThreshold":0,"type":"column","name":"Year 1 expenditure","data":[],"_colorIndex":0,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"Year 1 allowance","data":[],"_colorIndex":1,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"Year 2 expenditure","data":[],"_colorIndex":2,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"Year 2 allowance","data":[],"_colorIndex":3,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"Year 3 expenditure","data":[],"_colorIndex":4,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"Year 3 allowance","data":[],"_colorIndex":5,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"Year 4 expenditure","data":[],"_colorIndex":6,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"Year 4 allowance","data":[],"_colorIndex":7,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"Year 5 expenditure","data":[],"_colorIndex":8,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"Year 5 allowance","data":[],"_colorIndex":9,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"null","data":[],"_colorIndex":10,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"null","data":[],"_colorIndex":11,"_symbolIndex":0},{"data":[],"turboThreshold":0},{"data":[],"turboThreshold":0},{"data":[],"turboThreshold":0},{"data":[],"turboThreshold":0},{"data":[],"turboThreshold":0},{"data":[],"turboThreshold":0},{"data":[],"turboThreshold":0},{"data":[],"turboThreshold":0}],"caption":{"style":{"color":"#666666","fontFamily":"\"Lucida Grande\", \"Lucida Sans Unicode\", Verdana, Arial, Helvetica, sans-serif","fontSize":"14px"},"x":9,"y":1,"text":"<div>Information correct as of: November 2026</div>","useHTML":true},"stockTools":{"gui":{"enabled":false}},"navigation":{"events":{},"bindingsClassName":"tools-container"},"exporting":{"url":"https://api.everviz.com/export","sourceHeight":null,"sourceWidth":null},"labels":{"items":[]},"pane":{"background":[]},"responsive":{"rules":[]},"yAxis":{"title":{"useHTML":true,"text":"Accredited capacity (MW)\n"}},"annotations":[],"tooltip":{"valueSuffix":"e"},"data":{"csv":"\"Technology (simplified)\",\"2007-08\",\"2008-09\",\"2009-10\",\"2010-11\",\"2011-12\",\"2012-13\",\"2013-14\",\"2014-15\",\"2015-16\",\"2016-17\",\"2017-18\",\"2018-19\",\"2018-19\",\"2019-20\",\"2020-21\",\"2021-22\",\"2022-23\",\"2023-24\",\"2024-25\",\"2025-26\"\n\"Onshore wind\",694.66,605.67,501.27,513.19,1266.67,1516.46,884.61,366.31,0,3018.74,847.91,103.99,103.99,0,0,0.21,0.01,0,0,0\n\"Offshore wind\",190,90,352.04,1063.29,644.78,890.8,1033.34,423.66,49.5,0,1382.88,154.23,154.23,0,0,0,0,0,0,0\n\"Fuelled\",127.11,12.95,23.02,267.96,32.63,115.65,41.37,122.48,82.52,140.97,106.6,33.95,33.95,0,0,0,0,0,0,0\n\"Solar PV\",1.21,2.09,6.44,0.32,6.07,283.71,1204.85,2495.53,1261.47,766.68,57.59,0,0,0,0,0,0,0,0,0\n\"Landfill gas\",25.14,23.85,26.53,31.4,0,8.97,0.48,6.96,0,0.83,0,0,0,0,0,0,0,0,0,0\n\"Other\",15.65,124.27,14.06,14.54,1.1,12.53,11.57,14.07,2.9,31.55,0.57,0,0,0,0,0,0,0,0,0","seriesMapping":[{"x":0,"y":1,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":2,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":3,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":4,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":5,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":6,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":7,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":8,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":9,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":10,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":11,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":12,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":13,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":14,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":15,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":16,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":17,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":18,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":19,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20},{"x":0,"y":20,"technology_simplified":0,"2007_08":1,"2008_09":2,"2009_10":3,"2010_11":4,"2011_12":5,"2012_13":6,"2013_14":7,"2014_15":8,"2015_16":9,"2016_17":10,"2017_18":11,"2018_19":13,"2019_20":14,"2020_21":15,"2021_22":16,"2022_23":17,"2023_24":18,"2024_25":19,"2025_26":20}],"itemDelimiter":",","decimalPoint":".","columnTypes":["string","float","float","float","float","float","float","float","float","float","float","float","float","float","number","number","float","float","number","number","number"],"assignDataFields":[{"labels":"A","values":"B"},{"labels":"A","values":"C"},{"labels":"A","values":"D"},{"labels":"A","values":"E"},{"labels":"A","values":"F"},{"labels":"A","values":"G"},{"labels":"A","values":"H"},{"labels":"A","values":"I"},{"labels":"A","values":"J"},{"labels":"A","values":"K"},{"labels":"A","values":"L"},{"labels":"A","values":"M"},{"labels":"A","values":"N"},{"labels":"A","values":"O"},{"labels":"A","values":"P"},{"labels":"A","values":"Q"},{"labels":"A","values":"R"},{"labels":"A","values":"S"},{"labels":"A","values":"T"},{"labels":"A","values":"U"}]}};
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
      projectUUIDs: {'qVunmJEFF': 1},
    };

    loadInitialScript();

  } else {
    if (window.HighchartsCloud.externalCSS) window.HighchartsCloud.externalCSS.push(externalCSS);
    if (!window.HighchartsCloud.hasLoaded) {
      if (!window.HighchartsCloud.projectUUIDs) window.HighchartsCloud.projectUUIDs = {};

      if (!window.HighchartsCloud.projectUUIDs['qVunmJEFF']) {

        window.HighchartsCloud.projectUUIDs['qVunmJEFF'] = 1;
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
