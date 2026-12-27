(function () {
  //Inject code v5.2

  var highcharts = document.createElement('script');
  var injectVersion = 6;
  var cdn = 'https://app.everviz.com/resources/highcharts/11.4.8/';
  var loaded = 0;  
  var encodedUrl = encodeURI('https://https://app.everviz.com//show/lVeuoASKI');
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

  var legacyElementClassName = 'highcharts-lVeuoASKI';
  var elementClassName = 'everviz-lVeuoASKI';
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

  var options = {"chart":{"type":"column","polar":false,"height":511},"plotOptions":{"series":{"stacking":"normal","allowPointSelect":true,"states":{"select":{"color":"#EFFFEF","borderColor":"black","dashStyle":"dot"},"inactive":{"opacity":0.2}},"label":{"enabled":false},"marker":{"enabled":false},"lineWidth":3},"column":{"stacking":"normal"}},"yAxis":{"reversedStacks":true,"labels":{"format":"{value}"},"title":{"useHTML":true,"text":"GBP £s\n"}},"title":{"align":"left","x":10,"useHTML":true,"text":"<div><span style=\"font-size: 13px; color: rgb(38, 38, 38);\">Costs included in price cap level: payment by Direct Debit, January 2019 to March 2027</span></div>"},"subtitle":{"align":"left","x":10,"useHTML":true,"text":"\n"},"credits":{"href":"https://www.ofgem.gov.uk","position":{"x":-12,"y":-35},"style":{"fontSize":"14px","color":"#666666"},"text":"Source: Ofgem"},"lang":{"shortMonths":["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"],"weekdays":["Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"],"months":["January","February","March","April","May","June","July","August","September","October","November","December"],"numericSymbols":["k","M","G","T","P","E"],"decimalPoint":".","thousandsSep":","},"colors":["#e86e1e","#45286f","#e2c700","#cd1f45","#2363af","#51c1b5","#a1abb2","#9e712a","#0a4125","#a0b100","#000000","#9e712a","#51c1b5"],"legend":{"align":"center","verticalAlign":"bottom","itemMarginBottom":10,"x":0,"symbolRadius":2,"lineHeight":16,"margin":12,"alignColumns":false},"series":[{"turboThreshold":0,"type":"column","name":"% who are Detractors","data":[],"_colorIndex":0,"_symbolIndex":0,"colorByPoint":false},{"turboThreshold":0,"type":"column","name":"% who are Passive","data":[],"_colorIndex":1,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"% who are Promoters","data":[],"_colorIndex":2,"_symbolIndex":0},{"turboThreshold":0,"type":"column","name":"Net Promoter Score","data":[],"_colorIndex":3,"_symbolIndex":0},{"data":[],"turboThreshold":0,"_colorIndex":4,"_symbolIndex":0,"type":"column","color":"#2363af"},{"data":[],"turboThreshold":0,"_colorIndex":5,"_symbolIndex":0,"type":"column","color":"#2363af"},{"data":[],"turboThreshold":0,"_colorIndex":6,"_symbolIndex":0,"type":"column","color":"#000000"},{"data":[],"turboThreshold":0,"_colorIndex":7,"_symbolIndex":0,"type":"column","color":"#51c1b5"},{"data":[],"turboThreshold":0,"_colorIndex":8,"_symbolIndex":0,"type":"column","color":"#a1abb2"},{"data":[],"turboThreshold":0,"_colorIndex":9,"_symbolIndex":0,"type":"column","dashStyle":"ShortDash","marker":{"symbol":"circle"},"color":"#9e712a"},{"data":[],"turboThreshold":0,"type":"column","dashStyle":"ShortDash","color":"#0a4125"},{"data":[],"turboThreshold":0,"color":"#a0b100"},{"data":[],"turboThreshold":0,"type":"line","dashStyle":"ShortDash","color":"#a0b100"}],"stockTools":{"gui":{"enabled":false}},"navigation":{"bindingsClassName":"tools-container","events":{}},"labels":{"items":[]},"pane":{"background":[]},"responsive":{"rules":[]},"exporting":{"scale":2,"url":"https://api.everviz.com/export","sourceWidth":null,"sourceHeight":null},"accessibility":{"description":"This chart is a breakdown of the prepayment price cap (GBP £)"},"caption":{"style":{"fontFamily":"Default","color":"#5c5656","fontSize":"14px","fontWeight":"normal","fontStyle":"normal","fill":"#666666","width":"1184px"},"align":"left","x":9,"y":1,"text":"<div>Information correct as of November 2026</div>","useHTML":true},"tooltip":{"valueSuffix":""},"annotations":[],"xAxis":{"title":{"text":"\n","useHTML":true}},"data":{"csv":"\"Category\",\"Wholesale costs\",\"Adjustment allowance\",\"Network costs\",\"Policy costs\",\"Operating costs\",\"Operating Costs and Industry Charges \",\"Debt Related Costs\",\"Earnings Before Interest & Taxes (EBIT)\",\"VAT\",\"Direct debit payment method uplift allowance\",\"Headroom allowance\",\"Levelisation\",\"Total\"\n\"2018/19 winter\",367,0,209,103,183,,,17,45,11,10,,945\n\"2019 summer\",432,0,219,109,189,,,19,49,11,11,,1039\n\"2019/20 winter\",373,0,220,110,191,,,18,47,11,10,,979\n\"2020 summer\",349,0,221,116,196,,,17,46,11,10,,967\n\"2020/21 winter\",280,12,222,114,191,,,16,43,11,9,,899\n\"2021 summer\",338,19,225,119,192,,,18,47,11,10,,979\n\"2021/22 winter\",455,7,225,119,192,,,20,52,12,12,,1093\n\"2022 summer\",888,0,319,133,191,,,30,80,14,18,,1673\n\"Oct - Dec 2022\",2030,38,320,132,201,,,53,142,20,36,,2972\n\"Jan - Mar 2023\",2589,38,320,132,201,,,64,171,23,45,,3582\n\"Apr-June 2023\",1791,48,337,144,210,,,49,132,20,33,,2762\n\"July-Sept 2023\",865,54,342,144,210,,,32,84,15,19,,1766\n\"Oct - Dec 2023\",782,10,344,145,212,,,37,78,15,18,,1641\n\"Jan - Mar 2024\",857,10,344,145,212,,,38,82,15,19,0,1723\n\"Apr-June 2024\",628,24,333,172,214,,,36,72,15,16,10,1521\n\"July-Sept  2024\",534,24,328,172,214,,,35,67,14,15,10,1414\n\"Oct - Dec 24\",640,24,336,171,223,,,38,73,15,16,7,1543\n\"Jan - Mar 25\",656,24,336,171,223,,,39,74,15,17,7,1561\n\"Apr - June 25\",731,24,334,181,226,,,40,79,15,18,6,1655\n\"July - Sept 2025\",639,0,334,181,,205,45,38,73,,16,8,1541\n\"Oct - Dec 2025\",627,0,356,198,,209,47,38,75,,16,10,1576\n\"Jan - Mar 2026\",604,0,356,219,,217,47,39,75,,16,10,1584\n\"Apr - June 26\",573,0,416,97,,216,44,38,70,,14,9,1477\n\"July - Sept 2026\",729,0,416,96,,226,49,43,79,,17,9,1663\n\"Oct - Dec 2026\",812,0,417,96,,232,52,46,41,,18,8,1723\n\"Jan - Mar 2027\",1216,0,417,96,,232,65,52,55,,24,8,2166","seriesMapping":[{"x":0,"y":1,"category":0,"wholesale_costs":1,"adjustment_allowance":2,"network_costs":3,"policy_costs":4,"operating_costs":5,"operating_costs_and_industry_charges":6,"debt_related_costs":7,"earnings_before_interest_taxes_ebit":8,"vat":9,"direct_debit_payment_method_uplift_allowance":10,"headroom_allowance":11,"levelisation":12,"total":13},{"x":0,"y":2,"category":0,"wholesale_costs":1,"adjustment_allowance":2,"network_costs":3,"policy_costs":4,"operating_costs":5,"operating_costs_and_industry_charges":6,"debt_related_costs":7,"earnings_before_interest_taxes_ebit":8,"vat":9,"direct_debit_payment_method_uplift_allowance":10,"headroom_allowance":11,"levelisation":12,"total":13},{"x":0,"y":3,"category":0,"wholesale_costs":1,"adjustment_allowance":2,"network_costs":3,"policy_costs":4,"operating_costs":5,"operating_costs_and_industry_charges":6,"debt_related_costs":7,"earnings_before_interest_taxes_ebit":8,"vat":9,"direct_debit_payment_method_uplift_allowance":10,"headroom_allowance":11,"levelisation":12,"total":13},{"x":0,"y":4,"category":0,"wholesale_costs":1,"adjustment_allowance":2,"network_costs":3,"policy_costs":4,"operating_costs":5,"operating_costs_and_industry_charges":6,"debt_related_costs":7,"earnings_before_interest_taxes_ebit":8,"vat":9,"direct_debit_payment_method_uplift_allowance":10,"headroom_allowance":11,"levelisation":12,"total":13},{"x":0,"y":5,"category":0,"wholesale_costs":1,"adjustment_allowance":2,"network_costs":3,"policy_costs":4,"operating_costs":5,"operating_costs_and_industry_charges":6,"debt_related_costs":7,"earnings_before_interest_taxes_ebit":8,"vat":9,"direct_debit_payment_method_uplift_allowance":10,"headroom_allowance":11,"levelisation":12,"total":13},{"x":0,"y":6,"category":0,"wholesale_costs":1,"adjustment_allowance":2,"network_costs":3,"policy_costs":4,"operating_costs":5,"operating_costs_and_industry_charges":6,"debt_related_costs":7,"earnings_before_interest_taxes_ebit":8,"vat":9,"direct_debit_payment_method_uplift_allowance":10,"headroom_allowance":11,"levelisation":12,"total":13},{"x":0,"y":7,"category":0,"wholesale_costs":1,"adjustment_allowance":2,"network_costs":3,"policy_costs":4,"operating_costs":5,"operating_costs_and_industry_charges":6,"debt_related_costs":7,"earnings_before_interest_taxes_ebit":8,"vat":9,"direct_debit_payment_method_uplift_allowance":10,"headroom_allowance":11,"levelisation":12,"total":13},{"x":0,"y":8,"category":0,"wholesale_costs":1,"adjustment_allowance":2,"network_costs":3,"policy_costs":4,"operating_costs":5,"operating_costs_and_industry_charges":6,"debt_related_costs":7,"earnings_before_interest_taxes_ebit":8,"vat":9,"direct_debit_payment_method_uplift_allowance":10,"headroom_allowance":11,"levelisation":12,"total":13},{"x":0,"y":9,"category":0,"wholesale_costs":1,"adjustment_allowance":2,"network_costs":3,"policy_costs":4,"operating_costs":5,"operating_costs_and_industry_charges":6,"debt_related_costs":7,"earnings_before_interest_taxes_ebit":8,"vat":9,"direct_debit_payment_method_uplift_allowance":10,"headroom_allowance":11,"levelisation":12,"total":13},{"x":0,"y":10,"category":0,"wholesale_costs":1,"adjustment_allowance":2,"network_costs":3,"policy_costs":4,"operating_costs":5,"operating_costs_and_industry_charges":6,"debt_related_costs":7,"earnings_before_interest_taxes_ebit":8,"vat":9,"direct_debit_payment_method_uplift_allowance":10,"headroom_allowance":11,"levelisation":12,"total":13},{"x":0,"y":11,"category":0,"wholesale_costs":1,"adjustment_allowance":2,"network_costs":3,"policy_costs":4,"operating_costs":5,"operating_costs_and_industry_charges":6,"debt_related_costs":7,"earnings_before_interest_taxes_ebit":8,"vat":9,"direct_debit_payment_method_uplift_allowance":10,"headroom_allowance":11,"levelisation":12,"total":13},{"x":0,"y":12,"category":0,"wholesale_costs":1,"adjustment_allowance":2,"network_costs":3,"policy_costs":4,"operating_costs":5,"operating_costs_and_industry_charges":6,"debt_related_costs":7,"earnings_before_interest_taxes_ebit":8,"vat":9,"direct_debit_payment_method_uplift_allowance":10,"headroom_allowance":11,"levelisation":12,"total":13},{"x":0,"y":13,"category":0,"wholesale_costs":1,"adjustment_allowance":2,"network_costs":3,"policy_costs":4,"operating_costs":5,"operating_costs_and_industry_charges":6,"debt_related_costs":7,"earnings_before_interest_taxes_ebit":8,"vat":9,"direct_debit_payment_method_uplift_allowance":10,"headroom_allowance":11,"levelisation":12,"total":13}],"itemDelimiter":",","decimalPoint":".","columnTypes":["string","number","number","number","number","number","number","number","number","number","number","number","number","number"],"assignDataFields":[{"labels":"A","values":"B"},{"labels":"A","values":"C"},{"labels":"A","values":"D"},{"labels":"A","values":"E"},{"labels":"A","values":"F"},{"labels":"A","values":"G"},{"labels":"A","values":"H"},{"labels":"A","values":"I"},{"labels":"A","values":"J"},{"labels":"A","values":"K"},{"labels":"A","values":"L"},{"labels":"A","values":"M"},{"labels":"A","values":"N"}]}};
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
      projectUUIDs: {'lVeuoASKI': 1},
    };

    loadInitialScript();

  } else {
    if (window.HighchartsCloud.externalCSS) window.HighchartsCloud.externalCSS.push(externalCSS);
    if (!window.HighchartsCloud.hasLoaded) {
      if (!window.HighchartsCloud.projectUUIDs) window.HighchartsCloud.projectUUIDs = {};

      if (!window.HighchartsCloud.projectUUIDs['lVeuoASKI']) {

        window.HighchartsCloud.projectUUIDs['lVeuoASKI'] = 1;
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
