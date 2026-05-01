import Toybox.Application.Storage;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;

(:background)
class BtcPriceClient {
    var _callback;
    var _krakenEur;

    function initialize(callback) {
        _callback = callback;
        _krakenEur = null;
    }

    static function fetch(callback) {
        if (!(Toybox has :Communications)) {
            Storage.setValue("status", "No Communications");
            callback.invoke(false);
            return;
        }

        Storage.setValue("status", "Updating...");
        var client = new BtcPriceClient(callback);
        client.makeCoinGeckoRequest();
    }

    function makeCoinGeckoRequest() {
        var url = "https://api.coingecko.com/api/v3/simple/price?ids=bitcoin&vs_currencies=eur,usd&include_24hr_change=true";
        var options = {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };
        Communications.makeWebRequest(url, null, options, method(:onCoinGeckoResponse));
    }

    function onCoinGeckoResponse(responseCode as Number, data as Dictionary or String or Null) as Void {
        if ((responseCode == 200) && (data != null) && data.hasKey("bitcoin")) {
            var btc = data["bitcoin"];
            var eur = btc["eur"].toFloat();
            var usd = btc["usd"].toFloat();
            var change = null;
            if (btc.hasKey("usd_24h_change")) {
                change = btc["usd_24h_change"].toFloat();
            } else if (btc.hasKey("eur_24h_change")) {
                change = btc["eur_24h_change"].toFloat();
            }
            saveSuccess(eur, usd, change, "CoinGecko");
            _callback.invoke(true);
        } else {
            Storage.setValue("status", "CoinGecko failed, Kraken...");
            makeKrakenEurRequest();
        }
    }

    function makeKrakenEurRequest() {
        var krakenApi = "https://api.kraken.com/0/public/Ticker?pair=XBTEUR";
        var options = {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };
        Communications.makeWebRequest(krakenApi, null, options, method(:onKrakenEurResponse));
    }

    function onKrakenEurResponse(responseCode as Number, data as Dictionary or String or Null) as Void {
        if ((responseCode == 200) && (data != null) && data.hasKey("result")) {
            _krakenEur = parseKrakenLast(data);
            makeKrakenUsdRequest();
        } else {
            fail("Kraken EUR " + responseCode);
        }
    }

    function makeKrakenUsdRequest() {
        var krakenApiUsd = "https://api.kraken.com/0/public/Ticker?pair=XBTUSD";
        var options = {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };
        Communications.makeWebRequest(krakenApiUsd, null, options, method(:onKrakenUsdResponse));
    }

    function onKrakenUsdResponse(responseCode as Number, data as Dictionary or String or Null) as Void {
        if ((responseCode == 200) && (data != null) && data.hasKey("result")) {
            var usd = parseKrakenLast(data);
            var open = parseKrakenOpen(data);
            var change = null;
            if ((usd != null) && (open != null) && (open != 0.0)) {
                change = ((usd - open) / open) * 100.0;
            }
            if ((_krakenEur != null) && (usd != null)) {
                saveSuccess(_krakenEur, usd, change, "Kraken");
                _callback.invoke(true);
            } else {
                fail("Kraken parse");
            }
        } else {
            fail("Kraken USD " + responseCode);
        }
    }

    function parseKrakenLast(data) {
        var result = data["result"];
        var keys = result.keys();
        if (keys.size() == 0) { return null; }
        var ticker = result[keys[0]];
        return ticker["c"][0].toFloat();
    }

    function parseKrakenOpen(data) {
        var result = data["result"];
        var keys = result.keys();
        if (keys.size() == 0) { return null; }
        var ticker = result[keys[0]];
        return ticker["o"].toFloat();
    }

    function saveSuccess(eur, usd, change, source) {
        var eurValue = formatCurrencyK(eur, "kEUR");
        var usdValue = formatCurrencyK(usd, "kUSD");
        var changeValue = formatChange(change);
        var now = Time.now().value();
        var clock = System.getClockTime();
        var updatedLabel = clock.hour.format("%02d") + ":" + clock.min.format("%02d");

        Storage.setValue("btcEurValue", eurValue);
        Storage.setValue("btcUsdValue", usdValue);
        Storage.setValue("btcChangeValue", changeValue);
        Storage.setValue("btcUpdatedAt", now);
        Storage.setValue("btcUpdatedLabel", updatedLabel);
        Storage.setValue("btcSource", source);
        Storage.setValue("btcEurText", eurValue);
        Storage.setValue("btcUsdText", usdValue);
        Storage.setValue("btcChangeText", "24h " + changeValue);
        Storage.setValue("status", updatedLabel + " " + source);
        BtcComplicationPublisher.publishCachedOrPlaceholder();
    }

    function fail(message) {
        Storage.setValue("status", message);
        BtcComplicationPublisher.publishCachedOrPlaceholder();
        _callback.invoke(false);
    }

    static function isStale() {
        var updatedAt = Storage.getValue("btcUpdatedAt");
        if (updatedAt == null) { return true; }
        return (Time.now().value() - updatedAt) > (2 * 60 * 60);
    }

    static function formatCurrencyK(value, unit) {
        if (value == null) {
            return "--";
        }
        return (value / 1000.0).format("%.1f") + " " + unit;
    }

    static function formatChange(value) {
        if (value == null) {
            return "--";
        }
        var prefix = "";
        if (value > 0.0) { prefix = "+"; }
        return prefix + value.format("%.1f") + "%";
    }
}
