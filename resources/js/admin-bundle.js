import * as bootstrap from 'bootstrap';
import jQuery from 'jquery';
import select2 from 'select2';
import Swal from 'sweetalert2';
import Chart from 'chart.js/auto';

window.bootstrap = bootstrap;
window.$ = window.jQuery = jQuery;
if (typeof select2 === 'function') {
    select2(jQuery);
}
window.Swal = Swal;
window.Chart = Chart;
