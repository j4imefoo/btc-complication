import Toybox.Application;
import Toybox.Background;
import Toybox.System;
import Toybox.Time;

(:background)
class BtcBackgroundService {
    static function register() {
        if (Toybox has :Background) {
            Background.registerForTemporalEvent(new Time.Duration(15 * 60));
        }
    }
}

(:background)
class BtcServiceDelegate extends System.ServiceDelegate {
    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() {
        BtcPriceClient.fetch(method(:onPrice));
    }

    function onPrice(ok) {
        BtcComplicationPublisher.publishCachedOrPlaceholder();
        Background.exit(ok);
    }
}
