// https://hexdocs.pm/phoenix_live_view/js-interop.html#client-hooks
// Note: when using phx-hook, a unique DOM ID must always be set.

import { Chart } from "chart.js/auto";
import "chartjs-adapter-date-fns";
import autocolors from "chartjs-plugin-autocolors";

Chart.register(autocolors);

const ChartJsHook = {
  mounted() {
    const chartOptions = JSON.parse(this.el.dataset.chartOptions);
    const autocolorEnabled = this.el.dataset.autocolor === "true";
    const yLabelFormat = this.el.dataset.yLabelFormat;

    chartOptions.options.plugins ||= {};
    chartOptions.options.plugins.autocolors ||= {};
    chartOptions.options.plugins.autocolors.enabled = autocolorEnabled;

    chartOptions.options ||= {};
    chartOptions.options.scales ||= {};
    chartOptions.options.scales.y ||= {};
    chartOptions.options.scales.y.ticks ||= {};
    chartOptions.options.scales.y.ticks.callback = function (
      value,
      _index,
      _ticks
    ) {
      return formatValue(value, yLabelFormat);
    };

    // Create the chart
    const context = this.el.querySelector("canvas").getContext("2d");
    const chart = new Chart(context, chartOptions);

    const event = this.el.dataset.event;
    if (event) {
      window.addEventListener("phx:" + event, (e) => {
        chart.data.datasets = e.detail.datasets;
        chart.data.labels = e.detail.labels;
        chart.update();
      });
    }
  },
};

function formatValue(value, format) {
  switch (format) {
    case "dollars":
      return formatDollars(value);
      break;
    case "percent":
      return numberWithCommas(value) + "%";
      break;
    default:
      return numberWithCommas(value);
  }
}

function formatDollars(value) {
  return Intl.NumberFormat("en-US", {
    style: "currency",
    currency: "USD",
    maximumSignificantDigits: 3,
    notation: "compact",
  }).format(value);
}

function numberWithCommas(value) {
  return value.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
}

export default ChartJsHook;
