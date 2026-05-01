import Toybox.Application.Storage;
import Toybox.Complications;

(:background)
class BtcComplicationPublisher {
    static function publishCachedOrPlaceholder() {
        var eur = Storage.getValue("btcEurValue");
        var usd = Storage.getValue("btcUsdValue");
        var change = Storage.getValue("btcChangeValue");
        if (eur == null) { eur = "--"; }
        if (usd == null) { usd = "--"; }
        if (change == null) { change = "--"; }
        change = sanitizeChangeValue(change);

        if (BtcPriceClient.isStale()) {
            eur = eur + "*";
            usd = usd + "*";
            change = change + "*";
        }

        publish(eur, usd, change);
    }

    static function sanitizeChangeValue(value) {
        if (value == null) { return "--"; }
        var text = value.toString();
        var pctIndex = text.find("pct");
        if (pctIndex != null) {
            return text.substring(0, pctIndex) + "%";
        }
        return text;
    }

    static function publish(eurValue, usdValue, changeValue) {
        if (!(Toybox has :Complications)) {
            return;
        }

        Complications.updateComplication(0, {
            :shortLabel => "BTC EUR",
            :value => eurValue,
            :unit => null
        });

        Complications.updateComplication(1, {
            :shortLabel => "BTC USD",
            :value => usdValue,
            :unit => null
        });

        Complications.updateComplication(2, {
            :shortLabel => "BTC 24h",
            :value => changeValue,
            :unit => null
        });
    }
}
