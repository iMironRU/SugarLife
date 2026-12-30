import Foundation

/**
 СРОК ПОДПИСИ СБОРКИ.

 Свободная команда разработчика выдаёт provisioning profile на семь дней: после этого установленное
 приложение перестаёт открываться. До сих пор узнать срок было негде — ни на одном экране, — и
 вспоминали о нём, только когда телефон уже отказывался запускать программу.

 ЧИТАЕМ САМ ПРОФИЛЬ, ВШИЙ В СБОРКУ (`embedded.mobileprovision`): в нём и лежит дата. Файл — CMS-подпись,
 внутри которой открытым текстом едет XML-plist. Разбирать CMS нам незачем: нужный кусок — от `<?xml`
 до `</plist>` — читается как обычный plist. Проверять подпись профиля здесь тоже нечего: его положила
 в сборку сама Xcode, а совпадёт ли он с телефоном, решает iOS при установке.

 Если Apple однажды перестанет класть этот файл в сборку или формат изменится, ответ будет «не знаем»
 (nil), а не выдуманная дата: «неизвестно» здесь честнее правдоподобной цифры.
 */
enum ПодписьСборки {

    /// До какого момента действует профиль, вшитый в приложение. nil — профиля нет или он не прочитался.
    static func срок() -> Date? {
        guard let путь = Bundle.main.path(forResource: "embedded", ofType: "mobileprovision"),
              let данные = try? Data(contentsOf: URL(fileURLWithPath: путь)),
              let начало = данные.range(of: Data("<?xml".utf8)),
              let конец = данные.range(of: Data("</plist>".utf8)),
              начало.lowerBound < конец.upperBound,
              let plist = try? PropertyListSerialization.propertyList(
                  from: данные.subdata(in: начало.lowerBound..<конец.upperBound),
                  format: nil) as? [String: Any],
              let дата = plist["ExpirationDate"] as? Date
        else { return nil }
        return дата
    }
}
