// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Zap';

  @override
  String get homeTitle => 'Zap';

  @override
  String get profileTitle => 'Профиль';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get historyTitle => 'История';

  @override
  String get friendsTitle => 'Друзья';

  @override
  String get receiveTitle => 'Получить';

  @override
  String get sendTitle => 'Отправить';

  @override
  String get themeTitle => 'Тема';

  @override
  String get languageTitle => 'Язык';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get languageEnglish => 'Английский';

  @override
  String get languageHindi => 'Хинди';

  @override
  String get trayOpenZap => 'Открыть Zap';

  @override
  String get trayStatusTransferring => 'Zap — идёт передача';

  @override
  String get trayStatusReady => 'Zap — готов к приёму';

  @override
  String get trayCloseMessage =>
      'Zap продолжает работать в области уведомлений. Чтобы выйти, используйте меню значка.';

  @override
  String get onboardingSkip => 'Пропустить';

  @override
  String get onboardingContinue => 'Продолжить';

  @override
  String get onboardingFinish => 'Начать';

  @override
  String get onboardingSetupChecklist => 'Пройти чек-лист настройки';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'Шаг $step из $total';
  }

  @override
  String get onboardingDiscoverTitle => 'Находите устройства';

  @override
  String get onboardingDiscoverDescription =>
      'Устройства рядом появляются мгновенно. Без сопряжения и паролей — просто нажмите.';

  @override
  String get onboardingSelectTitle => 'Выберите файлы';

  @override
  String get onboardingSelectDescription =>
      'Фото, видео, документы. Соберите всё вместе и отправьте разом.';

  @override
  String get onboardingTransferTitle => 'Мгновенная передача';

  @override
  String get onboardingTransferDescription =>
      'Смотрите, как файлы перемещаются через комнату в реальном времени. Без облака и ожидания.';

  @override
  String get onboardingVerifyTitle => 'Всегда проверено';

  @override
  String get onboardingVerifyDescription =>
      'Каждая передача проверяется сквозным образом, поэтому файлы приходят в точности такими, какими были отправлены.';

  @override
  String get qrMyCodeTitle => 'Мой QR-код';

  @override
  String get qrSetupNotReadyTitle => 'QR-код ещё не готов';

  @override
  String get qrSetupNotReadyMessage =>
      'Дождитесь завершения регистрации устройства и снова откройте этот экран.';

  @override
  String get qrScanToConnect => 'Отсканируйте для подключения';

  @override
  String get qrConnectionCode => 'Код подключения';

  @override
  String get qrCopyConnectionCode => 'Скопировать код';

  @override
  String get qrConnectionCodeCopied => 'Код подключения скопирован';

  @override
  String get qrShowConnectionDetails => 'Показать данные подключения';

  @override
  String get qrHideConnectionDetails => 'Скрыть данные подключения';

  @override
  String get qrConnectionDetailsWarning =>
      'Делитесь этим кодом только с тем, с кем хотите соединиться.';

  @override
  String get ui4d2cf951 => 'Подключение…';

  @override
  String ui65393754(String p0) {
    return 'Получение… $p0%';
  }

  @override
  String get ui76fc465e => 'Что-то пошло не так';

  @override
  String get uife2079dc => 'Zap';

  @override
  String get ui2fce4529 => 'Signal';

  @override
  String get uidb9cc3e => 'Pulse';

  @override
  String get uib6e9217c => 'Bloom';

  @override
  String get ui7354314e =>
      'Электрический синий с тёплыми янтарными акцентами передачи.';

  @override
  String get uif39caff4 =>
      'Фиолетовое социальное сияние с синими акцентами связи.';

  @override
  String get ui3c45c2e2 =>
      'Янтарное движение с живыми зелёными акцентами завершения.';

  @override
  String get ui29cc3b47 => 'Дневной свет';

  @override
  String get ui3f412a9e => 'Затмение';

  @override
  String get uifc321421 => 'Полночь';

  @override
  String get uic2954bc2 => 'Назад';

  @override
  String get uicd86acc3 => 'Закрыть';

  @override
  String get ui9c70263c => 'Образец цвета';

  @override
  String get ui35afca3b => 'Отмена';

  @override
  String get uif28e14cf => 'Отправить';

  @override
  String get uiabcd3a39 => 'Удалить файл';

  @override
  String get uia0fee571 => 'Тип файла';

  @override
  String get ui1a36a166 => 'Ход выполнения';

  @override
  String get ui826bac69 => 'Скопировать код';

  @override
  String get ui5a13e946 => 'Очистить поиск';

  @override
  String get ui500e3555 => 'Показать пароль';

  @override
  String get uicd577cde => 'Скрыть пароль';

  @override
  String get uid36a45c0 => 'Отправка пока недоступна. Повторите попытку.';

  @override
  String get ui71ab25f5 => 'Не удалось прочитать некоторые выбранные элементы.';

  @override
  String get ui521fb838 => 'Заменить выбранные файлы?';

  @override
  String get uif18a56fc =>
      'Текущий черновик будет заменён файлами из Проводника.';

  @override
  String get uie4d54f63 => 'Заменить';

  @override
  String get uic7d473a => 'Выйти из Zap?';

  @override
  String get uiac87c7d =>
      'Активные передачи будут прерваны. Их можно повторить, когда Zap снова откроется.';

  @override
  String get uic7b3d356 => 'Выйти';

  @override
  String get ui545ead3e => 'Буфер обмена пуст';

  @override
  String get uicdff6b87 => 'Не удалось прочитать буфер обмена';

  @override
  String get uifbaf1b33 => 'Синхронизация получателей';

  @override
  String get ui2bb86d40 => 'Загрузка устройств и сохранённых получателей';

  @override
  String get ui4e570d50 => 'Синхронизация друзей';

  @override
  String get ui327af582 => 'Загрузка друзей и общих получателей';

  @override
  String get uiba669c74 => 'Передача идёт в фоне';

  @override
  String get uic60cabbb =>
      'iOS даёт около 30 секунд — не закрывайте приложение при передаче больших файлов.';

  @override
  String get uid3c61db7 => 'Центр уведомлений';

  @override
  String get ui6d267c97 => 'Отметить все как прочитанные';

  @override
  String get ui797a9445 => 'Очистить всё';

  @override
  String get ui265915f3 => 'Закрыть';

  @override
  String get uib057c8ee => 'Отправить на устройство';

  @override
  String get ui766a583e => 'Начать передачу';

  @override
  String get uif629ec3e => 'Чек-лист настройки';

  @override
  String get ui27ad7c16 => 'Вставить из буфера обмена';

  @override
  String get ui381d190f => 'Уведомления';

  @override
  String get ui9cb97ca5 => 'Стать невидимкой';

  @override
  String get ui48363871 =>
      'Друзья будут видеть вас офлайн, пока вы снова это не включите. Передачи, которые вы запускаете сами, продолжат работать.';

  @override
  String get ui24d8dcdf => 'Не удалось обновить статус';

  @override
  String get ui48ef35cc => 'Проверьте подключение и повторите попытку.';

  @override
  String get uie9ec213f => 'Быстрые действия';

  @override
  String get ui8f185e21 => 'Отправить текст или ссылку';

  @override
  String get ui6bbd49b1 => 'Делитесь заметками и ссылками';

  @override
  String get ui34f48578 => 'Отправить файлы';

  @override
  String get uieae74749 => 'Делитесь любыми файлами и медиа';

  @override
  String get ui13badd69 => 'Получить файлы';

  @override
  String get ui94f2d1a3 => 'Показать QR-код для подключения';

  @override
  String get ui334aaf1b => 'Сканировать QR';

  @override
  String get uiadef371b => 'Отсканируйте QR-код устройства';

  @override
  String get ui4b058728 => 'Настройки';

  @override
  String get ui4c7552b0 => 'Управление параметрами';

  @override
  String get ui50e888fe => 'Недавнее';

  @override
  String get ui708cee6e => 'Нет недавних действий';

  @override
  String get ui9e549ac6 => 'Здесь появятся завершённые передачи.';

  @override
  String get ui5213420e => 'Проверьте почту';

  @override
  String get ui679a51e9 => 'Сброс пароля';

  @override
  String uidcd01328(String p0) {
    return 'Мы отправили ссылку для сброса на $p0';
  }

  @override
  String get ui1742ce50 => 'Введите email, и мы пришлём ссылку для сброса.';

  @override
  String get ui5b7ba2af => 'Вернуться ко входу';

  @override
  String get ui43352167 => 'Email';

  @override
  String get ui94e61966 => 'email@example.com';

  @override
  String get uid36dc6d0 => 'Введите email';

  @override
  String get uib3bf70c => 'Введите корректный email';

  @override
  String get uie10f2988 => 'Отправить ссылку для сброса';

  @override
  String get ui16437fb6 => 'Имя пользователя сохранено';

  @override
  String get uif074a3a2 => 'Имя пользователя больше недоступно';

  @override
  String get ui1086715 =>
      'Выберите другое имя пользователя и повторите попытку.';

  @override
  String get uife04fc0 => 'Не удалось сохранить имя пользователя';

  @override
  String get uiddea5a0d => 'Выберите имя пользователя';

  @override
  String get uif86cc04a =>
      'Уникальное имя пользователя помогает друзьям найти вас в Zap.';

  @override
  String get uiab43d664 => 'Продолжить';

  @override
  String get ui1ed888f4 => 'Давайте войдём';

  @override
  String get ui377594b4 => 'Начните с зарегистрированного аккаунта';

  @override
  String get ui2cc30838 => 'Пароль';

  @override
  String get uif8b9b41 => 'Введите пароль';

  @override
  String get uic936ae54 => 'Пароль должен содержать не менее 6 символов';

  @override
  String get ui844e6efc => 'Запомнить меня';

  @override
  String get uie2619568 => 'Забыли пароль?';

  @override
  String get ui744be623 => 'Войти';

  @override
  String get ui50dc6622 => 'Создать аккаунт';

  @override
  String get ui54251ef9 => 'Создайте аккаунт, чтобы продолжить';

  @override
  String get ui3ec793ba => 'Письмо для подтверждения отправлено.';

  @override
  String get uid92a8284 => 'Email подтверждён. Открываем Zap.';

  @override
  String get ui39cc21f6 => 'Всё ещё ждём подтверждения.';

  @override
  String get ui50ec3767 => 'Подтвердите email';

  @override
  String get ui8904008f => 'Откройте ссылку из письма и вернитесь сюда.';

  @override
  String get uifdf49204 => 'Проверить статус подтверждения';

  @override
  String ui45102e8a(String p0) {
    return 'Отправить письмо повторно ($p0 с)';
  }

  @override
  String get ui329d64e6 => 'Отправить письмо повторно';

  @override
  String get ui7f914f2a => 'Введите корректный адрес электронной почты.';

  @override
  String get uif481a681 => 'Неверный email или пароль.';

  @override
  String get ui8e631098 => 'Проверьте email и пароль и повторите попытку.';

  @override
  String get uid3bc332e => 'Этот аккаунт отключён.';

  @override
  String get ui956341cc =>
      'Не удалось создать аккаунт. Попробуйте войти или используйте другой email.';

  @override
  String get uic9e0e45c => 'Выберите более надёжный пароль.';

  @override
  String get ui3d1de66e =>
      'Слишком много попыток. Подождите немного и повторите.';

  @override
  String get ui12b2ce2a => 'Вход по email и паролю не включён.';

  @override
  String get uidac1b838 => 'Этот способ входа уже привязан к другому аккаунту.';

  @override
  String get uia7731081 => 'Войдите снова, чтобы продолжить.';

  @override
  String get ui637088ba => 'Срок действия ссылки истёк. Запросите новую.';

  @override
  String get uia20799ab =>
      'Эта ссылка больше недействительна. Запросите новую.';

  @override
  String get ui1553cfbc => 'Это имя пользователя уже занято. Выберите другое.';

  @override
  String get ui3cf999d2 => 'Имя пользователя не соответствует требованиям.';

  @override
  String get uib583a9e3 => 'Неверный формат имени пользователя.';

  @override
  String get uib3c04cad => 'У вас нет прав на это действие.';

  @override
  String get uiad7b0fa9 => 'Войдите, чтобы продолжить.';

  @override
  String get ui452214db =>
      'Сервис временно недоступен. Повторите попытку позже.';

  @override
  String get ui24546606 => 'Обновление установлено';

  @override
  String ui98f5003c(String p0) {
    return 'Патч $p0 загружен. Перезапустите Zap, чтобы завершить обновление.';
  }

  @override
  String get uic309c973 =>
      'Загружено новое обновление. Перезапустите Zap, чтобы применить его.';

  @override
  String get ui8dfd6c42 => 'Запуск Zap…';

  @override
  String get uibbcf88 => 'Открываем Zap…';

  @override
  String get uid36ed6cc => '3–20 букв, цифр или подчёркиваний';

  @override
  String get ui1c08d4d9 => 'Имя пользователя';

  @override
  String get uic6127a81 => 'your_handle';

  @override
  String get ui373bfc47 => 'Используйте 3–20 букв, цифр или подчёркиваний';

  @override
  String get uiacf22070 => 'Выберите свободное имя пользователя';

  @override
  String get ui56a785a9 => 'Разрешить находить меня по имени пользователя';

  @override
  String get uid450faf4 =>
      'Этот параметр не связан с поиском по email, его можно изменить позже.';

  @override
  String get uif88ce2e9 => 'Надёжность пароля';

  @override
  String get ui49614039 => 'Я принимаю условия использования';

  @override
  String get ui2e6acad => 'Требуется согласие';

  @override
  String get ui909885ac => 'Примите условия использования.';

  @override
  String get uid0c9f614 =>
      'Письмо для подтверждения отправлено. Проверьте почту.';

  @override
  String get ui9010932f => 'Полное имя';

  @override
  String get ui45e079f8 => 'Иван Петров';

  @override
  String get ui55f3e10b => 'Введите имя';

  @override
  String get ui5ad9dc20 => 'Подтвердите пароль';

  @override
  String get uia8bf4976 => 'Пароли не совпадают';

  @override
  String get ui2c681f6f => 'Сейчас не удаётся выполнить поиск';

  @override
  String uifb1ac22a(String p0, String p1) {
    return 'Принято запросов: $p0/$p1';
  }

  @override
  String uie843d29a(String p0) {
    return 'Принято запросов: $p0';
  }

  @override
  String ui2ae1864f(String p0, String p1) {
    return 'Отклонено запросов: $p0/$p1';
  }

  @override
  String ui1d6dd199(String p0) {
    return 'Отклонено запросов: $p0';
  }

  @override
  String get ui1b6055cb => 'Удалить из друзей';

  @override
  String uie3423280(String p0) {
    return 'Удалить $p0 из друзей?';
  }

  @override
  String get ui21a5901d => 'Удалить';

  @override
  String get ui690f1139 => 'Заблокировать пользователя';

  @override
  String ui36189d23(String p0) {
    return 'Заблокировать $p0? Этот пользователь не сможет найти вас или отправить новые запросы.';
  }

  @override
  String get uibd074002 => 'Заблокировать';

  @override
  String get uib0a2dbb9 => 'Не удалось заблокировать пользователя';

  @override
  String get ui1e440972 => 'Сначала найдите того, кого можно добавить';

  @override
  String get ui765bc5a9 => 'Поиск по email';

  @override
  String get ui3c2dfe59 => 'Скрыто';

  @override
  String get ui9dada1a2 =>
      'Вас могут найти по началу адреса электронной почты.';

  @override
  String get ui8acc49b4 =>
      'Ваш профиль не будет отображаться в поиске по email в разделе «Найти людей».';

  @override
  String get uif955511d => 'Найти людей';

  @override
  String get ui6e1e19e9 => 'Поиск по имени пользователя или email';

  @override
  String get ui63cc7b7a => 'Друзья';

  @override
  String get ui65720d51 => 'Управляйте контактами и запросами';

  @override
  String get ui47a22ca6 => 'Запрос в друзья отправлен';

  @override
  String get ui499ffd12 => 'Новый запрос в друзья';

  @override
  String uie3932ed8(String p0) {
    return '$p0 отправил(а) вам запрос в друзья.';
  }

  @override
  String get ui8e251a0d => 'Удалён из друзей';

  @override
  String get ui83750471 => 'Не удалось удалить из друзей';

  @override
  String get uia12c6979 => 'Не удалось обновить избранное';

  @override
  String get uid4027991 => 'Запрос в друзья принят';

  @override
  String get uid349b94e => 'Не удалось принять запрос';

  @override
  String get ui3bde9a3a => 'Запрос в друзья отклонён';

  @override
  String get ui584d551d => 'Не удалось отклонить запрос';

  @override
  String get ui84cf15cb => 'Запрос в друзья отменён';

  @override
  String get ui266258b4 => 'Не удалось отменить запрос';

  @override
  String get uif4392052 => 'Пользователь заблокирован';

  @override
  String get ui33be84c3 => 'Пользователь разблокирован';

  @override
  String get ui71322d9f => 'О друге';

  @override
  String get ui13788018 => 'Быстро поделиться файлами';

  @override
  String get ui95ed8147 => 'Убрать из избранного';

  @override
  String get ui90dc84ec => 'Добавить в избранное';

  @override
  String get ui67624834 => 'Поиск друзей';

  @override
  String get ui5cf817d2 => 'Входящие';

  @override
  String get ui3171a39a => 'Массовые действия';

  @override
  String get ui74b18739 => 'Принять все запросы?';

  @override
  String ui4ecbf2b9(String p0) {
    return 'Будет принято входящих запросов: $p0.';
  }

  @override
  String get ui77e04f49 => 'Отклонить все запросы?';

  @override
  String uib763d4a9(String p0) {
    return 'Будет отклонено входящих запросов: $p0.';
  }

  @override
  String get uie28dfb9f => 'Исходящие';

  @override
  String get uia183c9ef => 'Подтвердить';

  @override
  String get ui3074e04b => 'Другие действия';

  @override
  String get uif42ffecf => 'Офлайн или скрыт';

  @override
  String get ui50b26149 => 'Принять';

  @override
  String get ui58eaef39 => 'Отклонить';

  @override
  String get uif47caeb8 => 'Мгновенно находите устройства рядом';

  @override
  String get ui4b7508ea =>
      'Устройства в вашей локальной сети Wi-Fi или точке доступа появляются сразу. Без кодов сопряжения и лишних шагов.';

  @override
  String get uiecaa0a37 => 'Сопряжение не нужно';

  @override
  String get ui3b47703b => 'Локальный Wi-Fi и точка доступа';

  @override
  String get ui91174e97 => 'Android и Windows';

  @override
  String get ui8da5a8b1 => 'Отправляйте что угодно без сжатия';

  @override
  String get uibe5273e7 =>
      'RAW-фото, 4K-видео, целые папки и большие архивы. Всё приходит побитово идентичным.';

  @override
  String get ui23b67f3b => 'Оригинальные 4K и RAW';

  @override
  String get ui8cd313dd => 'Без ограничений размера';

  @override
  String get ui2d382b77 => 'Целые папки';

  @override
  String get uic6706d3a => 'Максимальная скорость без облака';

  @override
  String get ui8dca926a =>
      'Файлы передаются напрямую между устройствами на полной скорости локальной сети. Ничего не проходит через облачный сервер.';

  @override
  String get uiad890318 => 'До 100+ МБ/с';

  @override
  String get ui9cc40c3b => 'Ноль облачного хранения';

  @override
  String get uibc3af3b2 => 'Работает офлайн';

  @override
  String get uidf37cdd1 => 'Приватность по умолчанию';

  @override
  String get ui4b56bf67 =>
      'Прямое P2P-соединение с криптографической проверкой. Ваши передачи не покидают комнату.';

  @override
  String get uia7f835fc => 'Сквозная проверка';

  @override
  String get ui15661eb9 => '100% на устройстве';

  @override
  String get ui4265a5f2 => 'Прямая P2P-связь';

  @override
  String get uie83ca5ee => 'Начать';

  @override
  String get ui65f50b6b => 'Пройти чек-лист настройки';

  @override
  String get ui49e4f6f5 => 'Полное качество';

  @override
  String get ui9570ab7e => 'Прямой P2P';

  @override
  String get uid8afe88c => 'Отправка журналов недоступна в веб-версии';

  @override
  String get ui6241dfc => 'Служба журналов недоступна';

  @override
  String get uic595853 => 'Файла журнала пока нет';

  @override
  String get uid7ecab2a => 'Файл журнала пуст';

  @override
  String get ui47971dfd => 'Очистка журналов недоступна в веб-версии';

  @override
  String get uid012157a => 'Журналы очищены';

  @override
  String get ui5bce1716 => 'Экспорт создан';

  @override
  String get ui2ffbfcdc => 'Не удалось создать экспорт';

  @override
  String get ui9c9a92a1 => 'Аккаунт удалён';

  @override
  String get ui644e46a1 => 'Не удалось удалить аккаунт';

  @override
  String get ui76a85421 => 'Удалить аккаунт';

  @override
  String get ui5a7b4d74 => 'Подтверждение';

  @override
  String get uicfeba444 => 'Введите DELETE';

  @override
  String get ui7b5830fd => 'Введите пароль';

  @override
  String get uid8100383 => 'Удалить навсегда';

  @override
  String get ui40192f12 => 'Аккаунт и данные';

  @override
  String get ui68ed19b4 => 'Опасная зона';

  @override
  String get ui4cbbbdfc => 'Запросить экспорт';

  @override
  String get uie87485d0 => 'Экспорт готов';

  @override
  String get ui6964bb19 => 'Скачать';

  @override
  String get ui37cb16ff => 'Политика конфиденциальности';

  @override
  String get ui70ad7706 => 'Проверить обновления';

  @override
  String get uif6458364 => 'Скопировать email';

  @override
  String get ui88c6d8b5 => 'Выйти';

  @override
  String get ui114b5092 => 'Выйти из Zap на этом устройстве?';

  @override
  String get uicd17328e => 'Профиль';

  @override
  String get ui81f51acc => 'Приложение';

  @override
  String get ui58fd874f => 'Передачи';

  @override
  String get ui9ea4ff9 => 'Подключение';

  @override
  String get ui31018b9f => 'Оформление';

  @override
  String get uida76db83 => 'Конфиденциальность и поиск';

  @override
  String get uifb84c56c => 'Аккаунт и безопасность';

  @override
  String get ui837a3d6 => 'Настройка';

  @override
  String get ui18916907 => 'Поддержка и о приложении';

  @override
  String get uia0c93121 => 'Доступ к фото и файлам';

  @override
  String get ui6a53f14d =>
      'Выбор файлов для отправки и папки для полученных файлов.';

  @override
  String get ui1684f7fd => 'QR-сопряжение через камеру';

  @override
  String get uibb8748ee => 'Для сопряжения устройств по QR-кодам.';

  @override
  String get uied8c0511 => 'Фоновые уведомления';

  @override
  String get ui8693f92b => 'Чтобы сообщать о завершении передач в фоне.';

  @override
  String get ui363398db => 'Экспорт ещё не создан';

  @override
  String get uiff45ebb4 => 'Email поддержки скопирован';

  @override
  String get uie90c6bba => 'Отправьте первый файл';

  @override
  String get ui829f4dad => 'Добавьте друга';

  @override
  String get ui3c004cbe => 'Настройте оповещения о передачах';

  @override
  String get ui9978a05f => 'Отсканируйте QR-код';

  @override
  String get ui547179c9 => 'Подключите получателя по QR';

  @override
  String get ui9eacf9c8 => 'Настройте профиль и аватар';

  @override
  String get uibc3b88aa => 'В сети';

  @override
  String get ui31c91431 => 'Показать мой QR';

  @override
  String get ui27acf320 => 'Устройства';

  @override
  String get ui6c31e08c => 'Редактировать профиль';

  @override
  String uid479447a(String p0) {
    return 'Отправить ссылку для сброса пароля на $p0?';
  }

  @override
  String get ui54c6f521 => 'Отправить ссылку';

  @override
  String get ui38e640cf => 'Письмо для сброса пароля отправлено';

  @override
  String get ui336da2ba => 'Не удалось отправить письмо для сброса';

  @override
  String get ui54d2ca80 => 'Данные аккаунта и экспорт';

  @override
  String get uia4b2c4d7 =>
      'Экспорт истории передач или управление данными аккаунта';

  @override
  String ui6d09e012(String p0) {
    return 'Отправить ссылку для сброса пароля на $p0';
  }

  @override
  String get ui8a2b0259 => 'Выберите язык';

  @override
  String get uif93c7238 => 'Выберите тему';

  @override
  String get ui4eaf7c92 => 'Тема';

  @override
  String get ui9a73db9b => 'Язык';

  @override
  String uid238c97c(String p0) {
    return 'Сейчас: $p0';
  }

  @override
  String get uid1d5de63 => 'Маршрутизация подключения';

  @override
  String get ui70ef668d => 'Настройки маршрутизации обновлены';

  @override
  String get uifc85b24a => 'Автоматически (рекомендуется)';

  @override
  String get uicfe7e163 =>
      'Автоматически выбирает самый быстрый доступный маршрут.';

  @override
  String get ui22fab1fb => 'Только локальная сеть (LAN)';

  @override
  String get ui1569be44 =>
      'Только прямые подключения. Интернет-ретрансляторы отключены.';

  @override
  String get ui98651be4 => 'Ретранслятор конфиденциальности (только TURN)';

  @override
  String get ui71aeb879 =>
      'Весь трафик идёт через серверы-ретрансляторы. Скрывает ваш IP.';

  @override
  String get uieaa9a274 => 'Свои серверы STUN/TURN';

  @override
  String get ui71c0f1f0 =>
      'stun:my-server.com:3478\n(по одному в строке, необязательно)';

  @override
  String get ui61efb279 => 'Сохранить изменения';

  @override
  String get ui7d7f936a => 'Автоматически (лучший маршрут)';

  @override
  String get uib66ebd5a => 'Расширенные настройки подключения';

  @override
  String get ui2bf6e11a =>
      'Не удалось обновить настройки компьютера. Повторите попытку.';

  @override
  String get uidb418603 => 'Поведение на компьютере';

  @override
  String get ui3a50cdbd => 'При закрытии Zap';

  @override
  String get uibf2098b8 => 'Запускать вместе с Windows';

  @override
  String get uic9d7cf4d => 'Добавить Zap в меню «Отправить» Проводника';

  @override
  String get uia61983c1 => 'Завершённые передачи';

  @override
  String get uie72ef35f => 'Уведомлять о завершении файлов';

  @override
  String get uic07e2bc4 => 'Запросы на передачу';

  @override
  String get ui23d195e1 => 'Оповещать о входящих файлах';

  @override
  String get uid40ba662 => 'Звуковые эффекты';

  @override
  String get ui9398a773 =>
      'Воспроизводить сигнал при завершении или сбое передачи';

  @override
  String get uiaf2641f5 => 'Тактильный отклик';

  @override
  String get uic21b5ad6 => 'Вибрация при нажатиях и результатах';

  @override
  String get uiecb1db73 => 'Тихие часы и исключения';

  @override
  String get ui442ba761 =>
      'Задайте тихое время и настройте оповещения для каждого друга';

  @override
  String get uib9d1cbf9 =>
      'Поиск по имени пользователя, видимость email, приглашения и заблокированные';

  @override
  String get uia2e83a6c => 'Настроить разрешения и параметры';

  @override
  String get uid3dc12ac => 'Связаться с поддержкой';

  @override
  String get ui541948d9 => 'Наши обязательства по конфиденциальности';

  @override
  String get ui51325705 => 'Сообщить о проблеме';

  @override
  String get uie8f636f6 => 'Отправить журналы или отзыв по email';

  @override
  String get uid98ffb79 => 'О Zap';

  @override
  String get uie0635379 => 'Версия и юридическая информация';

  @override
  String get ui9ccbf986 => 'Папка сохранения по умолчанию';

  @override
  String get uic4e2f181 => 'Загрузка…';

  @override
  String get ui254f60a5 => 'Выбор…';

  @override
  String get uia1de2fdd => 'Изменить';

  @override
  String get uie1eb1c2f => 'Обработка дубликатов';

  @override
  String get uib10902e => 'Действие с существующими файлами';

  @override
  String get ui509b7286 => 'Автоприём от друзей';

  @override
  String get uieeb2e737 => 'Не спрашивать для доверенных друзей';

  @override
  String get ui87c520ea => 'Данные и хранилище';

  @override
  String get ui2f9e56fd => 'Всего передач';

  @override
  String get ui8ff341c9 => 'Отправлено данных';

  @override
  String get ui1ebf690 => 'Получено данных';

  @override
  String get uife7aeb98 => 'Всего передано данных';

  @override
  String get uie54b24e9 => 'Очистить историю передач';

  @override
  String get ui10a76e23 => 'Очистить историю?';

  @override
  String get ui6cd71667 =>
      'Все записи истории передач будут удалены без возможности восстановления.';

  @override
  String get ui4a57fc2 => 'Очистить';

  @override
  String get uif77ba266 => 'История передач очищена';

  @override
  String get uic737aba3 => 'Имя не может быть пустым';

  @override
  String get ui2247edc5 => 'Профиль обновлён';

  @override
  String get uia2efbfb7 => 'Не удалось обновить профиль';

  @override
  String get ui4e167b8c => 'Отображаемое имя';

  @override
  String get uida35da87 => 'Введите имя';

  @override
  String get ui319d40af => 'Не удалось изменить имя пользователя';

  @override
  String get ui7dbb062c =>
      'Возможно, оно уже занято. Выберите другое и повторите попытку.';

  @override
  String get ui9560812f => 'Изменить имя пользователя';

  @override
  String get ui4d2d5d68 => 'Сохранить';

  @override
  String get uibe88f667 =>
      'Системное разрешение и настройки оповещений в приложении';

  @override
  String get ui66fb0320 => 'Настройки оповещений в приложении';

  @override
  String get uic663e65c =>
      'Эти переключатели сохраняются на этом устройстве и влияют только на то, что показывает Zap.';

  @override
  String get uie1ff4a96 => 'Входящие запросы на передачу';

  @override
  String get ui87ace084 =>
      'Показывает оповещение, когда кто-то хочет отправить вам файл.';

  @override
  String get ui84605b6d => 'Ход передачи';

  @override
  String get ui5d8a3798 => 'Показывает обновления во время передачи.';

  @override
  String get ui970e09a8 => 'Завершение передачи';

  @override
  String get uibd5cf30d =>
      'Показывает итоговое оповещение после завершения передачи.';

  @override
  String get ui721abce4 => 'Тихие часы';

  @override
  String get ui9eedccd0 =>
      'Отключает все уведомления в этот промежуток местного времени.';

  @override
  String get uia5605bc0 => 'Начало (ЧЧ:мм)';

  @override
  String get uid596144d => 'Конец (ЧЧ:мм)';

  @override
  String get uic08934ed => 'Сбросить тихие часы';

  @override
  String get uia61b1804 => 'Сохранить интервал';

  @override
  String get ui79d57a06 => 'Расширенные исключения';

  @override
  String get uiea0dd92d =>
      'Включите исключения для отдельных друзей или устройств.';

  @override
  String get ui2eed3132 => 'Исключения для друзей';

  @override
  String get ui99605347 =>
      'Разрешить правила уведомлений для отдельных контактов.';

  @override
  String get ui25d3a27d => 'Правила для друзей';

  @override
  String ui8d39bbdf(String p0) {
    return 'Настроено: $p0';
  }

  @override
  String get ui5c7cd9d8 => 'Исключения для устройств';

  @override
  String get ui3e9afb6a =>
      'Разрешить правила уведомлений для отдельных устройств.';

  @override
  String get ui97aa1d3 => 'Правила для устройств';

  @override
  String get ui760aaee6 => 'Уведомления включены';

  @override
  String get ui43bcacf1 =>
      'Уведомления всё ещё выключены. Их можно включить позже в системных настройках.';

  @override
  String get uif66eef1d => 'Не удалось сохранить настройки уведомлений';

  @override
  String get uid5487daf => 'Правила уведомлений для друзей';

  @override
  String get uif998f5a9 => 'Правила уведомлений для устройств';

  @override
  String get ui340586f3 => 'Запросы';

  @override
  String get uieb58d4c7 => 'Завершение';

  @override
  String get uifff00206 =>
      'Управляйте поиском по имени пользователя и email, запросами и блокировками';

  @override
  String get uiedfc4af6 => 'Имя пользователя не задано';

  @override
  String get uia9ac1cbb => 'Находить меня по имени пользователя';

  @override
  String get uia70e3092 =>
      'Ваш аккаунт можно найти по началу имени пользователя. Видимость в поиске по email при этом не меняется.';

  @override
  String get ui1ac70285 => 'Принимать новые запросы в друзья';

  @override
  String get ui432b5f5c =>
      'Выключите, чтобы не получать новые запросы через «Найти людей» и QR.';

  @override
  String get ui21e3bb05 => 'Показывать мой статус в сети';

  @override
  String get ui9e3aa962 =>
      'Выключите, чтобы для друзей вы были офлайн, пока пользуетесь Zap.';

  @override
  String get ui987c7d5f => 'Разблокировать';

  @override
  String get ui1ed50feb => 'Все файлы';

  @override
  String get ui277ef7e2 => 'Отменить выбор файлов?';

  @override
  String get uifbcf46f0 =>
      'У вас подготовлен набор для передачи. Если уйти сейчас, выбранные файлы будут удалены.';

  @override
  String get ui1e706c21 => 'Отменить';

  @override
  String get uid233d38c => 'Продолжить редактирование';

  @override
  String get ui4dce18e => 'Выбрать файлы';

  @override
  String get ui17ec53cb => 'Изображения';

  @override
  String get ui63609fed => 'Видео';

  @override
  String get ui88971439 => 'Аудио';

  @override
  String get ui8fcacbf2 => 'Документы';

  @override
  String get ui542fed8a => 'Папки';

  @override
  String uifee74d6e(String p0, String p1) {
    return 'Выбрано $p0 — всего $p1';
  }

  @override
  String get uib27e438d => 'Сначала выберите файлы, затем получателя.';

  @override
  String get uie71d1b30 => 'Файлы';

  @override
  String get uia6478e7c => 'Размер';

  @override
  String get ui7914d749 => 'Примерно';

  @override
  String get ui48d3f4c1 =>
      'Быстрее в одной сети Wi-Fi, медленнее через интернет.';

  @override
  String get uif99fb30d => 'Удалить недопустимые файлы';

  @override
  String get ui7c773c02 => 'Файлы не выбраны';

  @override
  String get uib1bca6e =>
      'Добавьте файлы или папку, чтобы собрать набор для передачи.';

  @override
  String get uife07306 => 'Имя';

  @override
  String get uid155d06d => 'Тип';

  @override
  String get uieb66e456 => 'Путь';

  @override
  String get ui8dd31791 => 'Готово';

  @override
  String get uib7b36609 => 'Выбрать получателя';

  @override
  String get uidd45c7bb => 'Добавить файлы';

  @override
  String get uiee6f9829 => 'Отсканировать QR-код';

  @override
  String get uiee58d1e6 => 'Недопустимый файл';

  @override
  String get uic554a193 => 'Недопустимый размер файла.';

  @override
  String get uif1892a1a => 'Файл слишком большой';

  @override
  String ui3ee793bb(String p0) {
    return 'Максимальный размер — $p0 ГБ.';
  }

  @override
  String get ui625e6b4b => 'С этого устройства нельзя отправить';

  @override
  String get ui15fdc3ba =>
      'Это устройство не может устанавливать прямые соединения. Обновите Zap или отправьте с другого устройства.';

  @override
  String get uia7785792 => 'Нужно быть друзьями';

  @override
  String get uif572bb6b => 'Файлы можно отправлять только друзьям.';

  @override
  String get ui1ad8fd82 => 'Набор слишком большой';

  @override
  String uif1a39bc(String p0) {
    return 'Общий размер превышает $p0 ГБ.';
  }

  @override
  String get uiad344b0c => 'Друг, похоже, офлайн';

  @override
  String ui6683a89c(String p0) {
    return '$p0, похоже, офлайн. Всё равно отправить запрос?';
  }

  @override
  String get ui95b82514 => 'Всё равно отправить';

  @override
  String get ui81d492e6 => 'Достигнут лимит';

  @override
  String ui2bdd8816(String p0, String p1, String p2) {
    return 'Одному получателю можно отправить не более $p0 запросов за $p1. Повторите через $p2.';
  }

  @override
  String ui4ef954ed(String p0) {
    return 'В очереди передач: $p0';
  }

  @override
  String get ui6fb649ee => 'Не удалось начать передачу. Повторите попытку.';

  @override
  String get uie3cc5c0a => 'Удалено из очереди';

  @override
  String get uifc966021 => 'Устройство не готово';

  @override
  String get uiae9f3da4 => 'Повторите попытку чуть позже.';

  @override
  String get ui9021f278 => 'Ожидание подключения отправителя…';

  @override
  String get ui92243173 => 'Передача принята';

  @override
  String get ui6c1f346c => 'Запрос уже обработан';

  @override
  String get ui4896335f => 'Другое устройство уже приняло или отклонило его.';

  @override
  String get ui14d643a6 => 'Не удалось принять';

  @override
  String get uiae4bc148 =>
      'Откройте Zap и попробуйте принять ещё раз чуть позже.';

  @override
  String get ui9b539395 => 'Передача завершена.';

  @override
  String get ui7c1c51d0 => 'Отправитель остановил передачу.';

  @override
  String get ui878b22e0 =>
      'Истекло время ожидания хода передачи от отправителя.';

  @override
  String get uicdb373ba => 'Нет доступа к ходу передачи отправителя.';

  @override
  String get ui7128e835 => 'Не удалось получить ход передачи отправителя.';

  @override
  String ui8abd0241(String p0) {
    return 'Получение от $p0';
  }

  @override
  String get ui38a50b10 => 'Используются сохранённые настройки получения.';

  @override
  String get ui1aeb17a2 => 'Входящие файлы';

  @override
  String get uiaf565765 => 'Входящий файл';

  @override
  String get ui708f6d67 => 'Недостаточно места';

  @override
  String get ui9a8f1dc1 => 'Выберите другую папку и повторите попытку.';

  @override
  String get ui7b9999aa => 'Нажмите «Повторить», чтобы продолжить отправку.';

  @override
  String get uie8a961bd => 'Исходные файлы больше недоступны.';

  @override
  String get ui18c6da5f =>
      'Отсутствующие файлы исключены из повторной попытки.';

  @override
  String get ui8036af59 => 'Повторить';

  @override
  String get ui34a5f472 => 'Ожидание принятия…';

  @override
  String get uif5910557 => 'Отправить снова';

  @override
  String get ui8d95e2ad => 'Повторить набор';

  @override
  String get uia884d27c => 'Не удалось отправить запрос на передачу';

  @override
  String get ui3688ca7f => 'Нажмите «Отмена», чтобы остановить';

  @override
  String get ui6437cb8b => 'Повторить подключение';

  @override
  String get uie182a7a6 => 'Прямое соединение установлено.';

  @override
  String get ui5bfa2ae0 => 'Получатель подтвердил сохранение файла.';

  @override
  String ui93faae63(String p0) {
    return 'Отменено пользователем $p0.';
  }

  @override
  String get ui7cbb7401 => 'Передача отменена.';

  @override
  String get ui9b839d1 => 'Нет доступа при проверке статуса запроса.';

  @override
  String get ui1bae747e => 'Запрос на передачу больше недоступен';

  @override
  String get ui61753079 => 'Получатель не принял передачу.';

  @override
  String get ui3434c2ff => 'Друг не принял передачу.';

  @override
  String get ui3e21cc4b => 'Друг не принял передачу';

  @override
  String get uia9b0c64 => 'Отменено вами.';

  @override
  String get uidc1b10a2 => 'Отменено вами';

  @override
  String get ui35eb80b5 => 'Передача отменена';

  @override
  String get uif93b3e8e => 'Время подключения истекло. Повторите попытку.';

  @override
  String get uidf515d7 => 'Отменить передачу?';

  @override
  String uib454ab75(String p0) {
    return 'Это остановит $p0 и завершит текущий сеанс.';
  }

  @override
  String get ui8228f82b => 'Продолжить передачу';

  @override
  String get ui5f355512 => 'Отменить передачу';

  @override
  String get ui6d23bbbc => 'Остановка передачи…';

  @override
  String get uib6e11c0e => 'Файл получен';

  @override
  String get ui538b10e9 => 'Открыть';

  @override
  String get ui63890d31 => 'Показать в папке';

  @override
  String get uia130993f => 'Уже идёт другая передача';

  @override
  String get ui17da6d71 =>
      'Дождитесь окончания текущей передачи и повторите попытку.';

  @override
  String ui10380094(String p0) {
    return 'Текущий сеанс: $p0';
  }

  @override
  String get ui3f5decad => 'Файл и запись в истории удалены';

  @override
  String get uifd4a0565 => 'Удалено из истории';

  @override
  String get uia8594442 => 'Файл больше недоступен';

  @override
  String get uibd78d3a1 => 'Открытие недоступно на этой платформе';

  @override
  String get ui7607c754 => 'Показ в папке недоступен на этой платформе';

  @override
  String uie369b5f1(String p0) {
    return 'Устройство «$p0» снова на связи. Возобновляем прерванную передачу…';
  }

  @override
  String ui9dd9e17a(String p0) {
    return 'Друг «$p0» в сети. Возобновляем прерванную передачу…';
  }

  @override
  String get ui9ed8952 => 'Выбранные файлы больше недоступны';

  @override
  String uic2540667(String p0) {
    return 'Подготовлено к повторной отправке файлов: $p0';
  }

  @override
  String get uifed724f6 => 'Файл готов. Выберите получателя.';

  @override
  String get uiba26331a => 'Набор больше недоступен';

  @override
  String get uic658d87d => 'Файлы больше недоступны';

  @override
  String ui56056156(String p0) {
    return 'Повторная отправка $p0…';
  }

  @override
  String ui9a89f696(String p0) {
    return 'Файлов: $p0';
  }

  @override
  String get uia2a24532 => 'Сведения о файле и передаче';

  @override
  String get uic6ad2d39 => 'Сведения о файле';

  @override
  String get ui84aecf35 => 'Состояние на диске';

  @override
  String get ui789c166c => 'Доступен локально';

  @override
  String get ui21b18e23 => 'Нет на устройстве';

  @override
  String get uifd6a4df1 => 'Путь хранения';

  @override
  String get ui8f1204 => 'Сведения о передаче';

  @override
  String get ui61fefc0a => 'Направление';

  @override
  String get ui1e9b3a8b => 'Отправленный файл';

  @override
  String get uifb1b510 => 'Полученный файл';

  @override
  String get ui3d8e8284 => 'Собеседник';

  @override
  String get ui282db3b3 => 'Завершено';

  @override
  String get ui6ed44af3 => 'Маршрут передачи';

  @override
  String get uic2fe21db => 'Безопасность';

  @override
  String get ui5a874e8 => 'Сквозное шифрование';

  @override
  String get uic01ba290 => 'Обычное соединение';

  @override
  String get uibd385078 => 'Скопировано в буфер обмена';

  @override
  String get uiaf6bd13a => 'Автовозобновление при переподключении';

  @override
  String get ui53557dd =>
      'Автоматически начинает передачу, когда собеседник в сети';

  @override
  String get ui210d68ec => 'Поделиться квитанцией';

  @override
  String get ui2514b55c => 'Отправить файл повторно';

  @override
  String get ui74b93237 => 'Квитанция экспортирована';

  @override
  String get ui2094b3ad => 'Не удалось экспортировать подтверждение';

  @override
  String get ui500bcacd => 'Недопустимый путь к файлу';

  @override
  String get ui1acb7a85 => 'Не удалось открыть файл';

  @override
  String get ui8d6d2c2f => 'Ошибка при открытии файла';

  @override
  String get ui59caa9be => 'Не удалось поделиться файлом';

  @override
  String get ui3e890e04 => 'Открыть в…';

  @override
  String get ui4f856dd8 => 'Поделиться';

  @override
  String get uiec24245 => 'Подробности';

  @override
  String get uie3e47f => 'Файла больше нет на диске';

  @override
  String get uiff50eb3 =>
      'Предпросмотр для этого типа файлов не поддерживается';

  @override
  String get ui7beee351 => 'Удалить файлы';

  @override
  String ui91b42fd0(String p0) {
    return 'Выбранные передачи ($p0) будут навсегда удалены с этого устройства и из истории.';
  }

  @override
  String get ui5797ea6a => 'Удалить';

  @override
  String get uie7409664 => 'Передач пока нет';

  @override
  String get uie7ed6381 =>
      'Здесь появятся завершённые, неудачные, просроченные и отменённые передачи, чтобы их можно было быстро открыть, отправить повторно и восстановить.';

  @override
  String get ui3f5279c5 => 'Данные';

  @override
  String get ui9c85df05 => 'Открыть файл';

  @override
  String get ui136a35ae => 'Подробнее';

  @override
  String get uib26d54ce => 'Выбор / Массовое действие';

  @override
  String get ui5f9ef9c3 => 'Удалить из истории';

  @override
  String get uicc200e59 => 'Неизвестно';

  @override
  String get uif333e253 => 'Зашифровано';

  @override
  String get ui7d96597f => 'История';

  @override
  String uic25fc0d8(String p0, String p1, String p2) {
    return 'Передач: $p0  •  отправлено $p1  •  объём $p2';
  }

  @override
  String get ui3813826e => 'Очистить историю';

  @override
  String get uic8612678 => 'Удалить файл';

  @override
  String uiea033631(String p0) {
    return '«$p0» будет навсегда удалён с этого устройства и из истории.';
  }

  @override
  String get uid485938d => 'Открыть с помощью…';

  @override
  String get ui1236df3e => 'Поделиться файлом';

  @override
  String get ui38781f66 => 'Отправить набор повторно';

  @override
  String get ui121c8c1e => 'Отправить повторно';

  @override
  String get ui5d8d5261 => 'Автоприём с доверенного устройства';

  @override
  String uid2ed9494(String p0) {
    return 'Сохранение в $p0';
  }

  @override
  String uiddec938b(String p0) {
    return 'Загрузка $p0…';
  }

  @override
  String get ui7348bc60 =>
      'Готовим выбранное устройство к автоматическому приёму.';

  @override
  String get ui1c278f46 =>
      'Устройство получателя подтвердило сохранение файла.';

  @override
  String get uibf2605b5 => 'Устройство получателя не подключилось вовремя.';

  @override
  String get ui7ecf7d6a => 'Время подключения истекло';

  @override
  String get ui9d6aad16 => 'Проверьте сеть и повторите попытку.';

  @override
  String get ui57610f00 => 'Не удалось отменить передачу';

  @override
  String get ui7a27ff7d => 'Сканировать код';

  @override
  String get ui912a6556 => 'Ввести код';

  @override
  String get ui5d7875 => 'Код или ссылка для подключения';

  @override
  String get uidb89a899 => 'Подключить';

  @override
  String ui69e2109a(String p0) {
    return 'Отправка $p0';
  }

  @override
  String get ui213e90fa => 'Попробовать снова';

  @override
  String get ui14f08730 => 'Ручной ввод кода';

  @override
  String get ui87f62cb7 => 'Проверка…';

  @override
  String get uicc19f4c0 => 'Мой код';

  @override
  String get ui9662f8e6 => 'Ссылка скопирована в буфер обмена';

  @override
  String get uia15f37e4 => 'Скопировать ссылку для подключения';

  @override
  String get ui8aa23e3f => 'Скрыть подробности';

  @override
  String get uidc152062 => 'Показать подробности';

  @override
  String get ui81adfaaa => 'Код подключения скопирован';

  @override
  String get ui26237259 =>
      'Код подключения должен начинаться с «Zap://connect»';

  @override
  String get uia726bd10 => 'Неверный формат кода подключения';

  @override
  String get uid1dcc966 => 'В коде подключения не хватает обязательных данных';

  @override
  String get ui1db070cf =>
      'В коде подключения нет данных пользователя. Вставьте ссылку целиком.';

  @override
  String uifeb00abc(String p0) {
    return 'Подключение к $p0…';
  }

  @override
  String get uidfbac333 =>
      'Устройство ещё не зарегистрировано. Повторите попытку чуть позже.';

  @override
  String get ui91379574 => 'Для подключения нужно войти в аккаунт';

  @override
  String get ui70048249 => 'Не удалось обработать код подключения';

  @override
  String get uic5358468 => 'Сканировать QR-код';

  @override
  String get uida059c79 => 'Наведите камеру на QR-код Zap';

  @override
  String ui330fe8a5(String p0) {
    return 'Отправить $p0?';
  }

  @override
  String get ui86b3c8a8 => 'Перед отправкой сверьте имя на другом устройстве.';

  @override
  String get ui65293d55 => 'Ручное подключение';

  @override
  String get uia16fe8e4 =>
      'Сканирование QR недоступно на этой платформе. Введите код подключения вручную:';

  @override
  String get uicbc2fe2 => 'Код подключения';

  @override
  String get uief97074d => 'Zap://connect?id=...';

  @override
  String get ui659f8cca => 'Нужен доступ к камере';

  @override
  String get uid014e1bd =>
      'Доступ к камере заблокирован в системных настройках. Откройте настройки, чтобы включить его, или введите код подключения вручную.';

  @override
  String get uic55522fc =>
      'Для сканирования QR-кодов нужен доступ к камере. Откройте настройки, чтобы включить его, или введите код подключения вручную.';

  @override
  String get ui1336b4d6 => 'Открыть настройки';

  @override
  String get ui34462 => 'Ввести вручную';

  @override
  String get uif96641ba => 'Сначала выберите файлы для отправки';

  @override
  String get ui79b86482 => 'Выберите устройство рядом';

  @override
  String get ui14c7dcec => 'Вход выполнен с вашим аккаунтом';

  @override
  String ui5f6451c1(String p0) {
    return 'Устройство $p0';
  }

  @override
  String get uiad97af38 => 'Ожидание активного подключения.';

  @override
  String get uidb6dc985 => 'Набор отменён пользователем.';

  @override
  String ui24e3c7be(String p0) {
    return 'Пропущен нечитаемый файл: $p0';
  }

  @override
  String get uif5dcb0bb => 'Выберите друга';

  @override
  String get ui6d441aba => 'Локальное подключение недоступно';

  @override
  String get ui9620257b =>
      'Выберите устройство рядом в той же сети Wi-Fi или точке доступа либо выберите «Интернет».';

  @override
  String ui6e664a47(String p0) {
    return 'Пользователь с email $p0 не найден';
  }

  @override
  String get ui567eaecc => 'Получатель отклонил передачу.';

  @override
  String get ui5717ee8e => 'В принятом запросе нет целевого устройства.';

  @override
  String get ui28765aea => 'Получатель не отвечает.';

  @override
  String get uie1be7ddb => 'Папки здесь не поддерживаются';

  @override
  String get uia55cd584 =>
      'Выбор папок доступен в мобильной и настольной версиях.';

  @override
  String get ui52b8bfaa => 'Папка пуста';

  @override
  String get uiaa3f8ce0 => 'Выберите папку с файлами для отправки.';

  @override
  String get ui58742b43 => 'Папка добавлена';

  @override
  String uiec8c7db2(String p0, String p1) {
    return 'Добавлено файлов из $p1: $p0.';
  }

  @override
  String uicc0eb1a(String p0) {
    return 'Пропущено дубликатов: $p0';
  }

  @override
  String get ui835808fb => 'Передача началась';

  @override
  String ui856d5122(String p0, String p1) {
    return 'Файлов в очереди для $p1: $p0.';
  }

  @override
  String get ui300cf4c9 =>
      'Подключите оба устройства к одной сети Wi-Fi или точке доступа либо выберите «Интернет».';

  @override
  String get uibdb86db1 => 'Сначала выберите файлы';

  @override
  String get ui1d90bf8e =>
      'Выберите один или несколько файлов, прежде чем выбирать получателя.';

  @override
  String get ui894da8a3 => 'Для отправки файлов нужно войти в аккаунт';

  @override
  String get uiee3b7825 =>
      'Повторная отправка недавних файлов здесь недоступна';

  @override
  String get ui7898aac4 => 'Выберите файлы в браузере обычным способом.';

  @override
  String get uie6036a04 => 'Последний файл больше недоступен';

  @override
  String ui4757389d(String p0) {
    return 'Выберите другой файл для отправки $p0.';
  }

  @override
  String get uie70470ef =>
      'Выберите устройство в той же сети Wi-Fi или точке доступа либо используйте «Интернет».';

  @override
  String get ui8aca607b => 'Принято на этом устройстве.';

  @override
  String get uid365c52f => 'Ожидание подключения…';

  @override
  String get uia83cf3e4 => 'Требуется вход';

  @override
  String get uifc27d663 => 'Войдите, прежде чем отправлять файлы.';

  @override
  String get ui141b4d41 => 'Сначала подтвердите email';

  @override
  String get ui82ed0536 =>
      'Проверьте почту, подтвердите аккаунт и повторите попытку.';

  @override
  String get uic66ecba3 =>
      'Вытеснено: достигнут максимум активных удалённых передач.';

  @override
  String get ui9710b1e6 => 'Передача вытеснена';

  @override
  String ui222d636a(String p0) {
    return 'Достигнут лимит в $p0 активных удалённых передач. Самая старая передача отменена.';
  }

  @override
  String get uia20e7220 => 'Входящий запрос на файл';

  @override
  String get ui9396bdf6 => 'Сохранение в выбранную папку.';

  @override
  String uif03a7352(String p0) {
    return 'Это остановит $p0 и разорвёт текущее подключение.';
  }

  @override
  String get ui7a1a59cc => 'Отправить';

  @override
  String get ui792e2160 => 'Выберите получателя, затем файлы.';

  @override
  String ui31d6d95d(String p0) {
    return 'Выберите получателя для $p0.';
  }

  @override
  String get uic627bfbe => 'Изменить файлы';

  @override
  String get ui95bc003f => 'Поиск получателей';

  @override
  String get ui301a1bca => 'Рядом';

  @override
  String get ui17b9f9c => 'Мои устройства';

  @override
  String get ui2db80312 => 'Прямой приём по Wi-Fi недоступен';

  @override
  String get uif71092f2 =>
      'Это устройство не смогло запустить локальный сервер передачи, поэтому другие устройства не могут отправлять на него файлы напрямую по Wi-Fi. Передачи через интернет по-прежнему работают.';

  @override
  String get uid740be84 => 'Маршрут: сокет LAN';

  @override
  String get ui44cad7a6 => 'Сохранено на этом устройстве через LAN.';

  @override
  String get uif9663874 => 'Пропущено: файл уже существует.';

  @override
  String get ui2b5d3fd5 => 'Сохранено на устройстве получателя через LAN.';

  @override
  String ui32ab404a(String p0) {
    return 'Сбой передачи по LAN: $p0';
  }

  @override
  String ui927195cc(String p0) {
    return 'Маршрут: сокет LAN | $p0';
  }

  @override
  String uif0a4409(String p0, String p1) {
    return 'Маршрут: сокет LAN | $p0 | $p1';
  }

  @override
  String get ui9dadb872 => 'Маршрут: нативная передача рядом';

  @override
  String get ui5e6f1bf1 =>
      'Сохранено на этом устройстве через нативную передачу рядом.';

  @override
  String get ui2a951d42 => 'Входящий файл рядом';

  @override
  String get ui48eddaf4 => 'Получатель отклонил нативную передачу рядом.';

  @override
  String get ui69cd4420 => 'Войдите снова, чтобы использовать передачу рядом.';

  @override
  String get ui54878ff8 =>
      'Для передачи рядом это устройство должно завершить регистрацию.';

  @override
  String get uif36a7f67 =>
      'Не удалось запустить передачу рядом. Повторите попытку.';

  @override
  String uic06fb671(String p0) {
    return 'Видимо рядом в течение $p0';
  }

  @override
  String uib026ff84(String p0) {
    return 'Не удалось запустить передачу рядом. $p0';
  }

  @override
  String get uif0447a17 =>
      'Подключитесь к той же сети Wi-Fi или точке доступа, чтобы использовать локальную отправку.';

  @override
  String get uic52d5021 => 'Передача рядом готова.';

  @override
  String get ui3b79aa8 => 'Отменено получателем.';

  @override
  String get ui1a22b397 =>
      'Нажмите «Повторить», чтобы продолжить в той же локальной сети.';

  @override
  String get ui584b2813 => 'Проверка устройства рядом';

  @override
  String get uie526e4a9 => 'Код совпадает';

  @override
  String get uiaef49b77 => 'Сеанс передачи рядом истёк';

  @override
  String get ui1172895a => 'Откройте передачу рядом и повторите попытку.';

  @override
  String get uibff05de0 => 'Передача рядом недоступна';

  @override
  String get ui7dd1497a => 'Передача рядом отклонена';

  @override
  String get uic48aaa77 => 'Отменить передачу?';

  @override
  String get ui76e862a => 'Продолжить';

  @override
  String get ui8f6e8163 => 'Сбой передачи';

  @override
  String get ui8e848f3 => 'Не удалось прочитать выбранный файл в этом сеансе.';

  @override
  String get ui993a9730 => 'LAN';

  @override
  String get ui7bfbbbbc => 'Напрямую';

  @override
  String get uibeea5c62 => 'Ретранслятор';

  @override
  String get uic0cc603d => 'Сбалансированный';

  @override
  String get uie7f50dc1 => 'Оптимизировано для LAN';

  @override
  String get ui55e92233 => 'Оптимизировано для ретранслятора';

  @override
  String get uibecb56cc =>
      'Проверьте передачу на этом устройстве, чтобы продолжить.';

  @override
  String get ui8061cac0 => 'Входящая передача';

  @override
  String ui66888157(String p0) {
    return '$p0 готово к проверке.';
  }

  @override
  String get uieaf9dad1 => 'Только прямые подключения';

  @override
  String get uia966d0f0 =>
      'Серверы-ретрансляторы сейчас недоступны. Передачи будут использовать прямые подключения и могут не работать в сетях с ограничениями.';

  @override
  String uid66e00f2(String p0) {
    return 'Требуется действие: проверьте $p0';
  }

  @override
  String ui75655f13(String p0) {
    return '$p0 хочет отправить вам файл';
  }

  @override
  String get ui7f9bd4c => 'Не удалось получить этот файл';

  @override
  String get uia62c1875 => 'Не удалось отправить этот файл';

  @override
  String get uia4392345 => 'Получение';

  @override
  String get ui83fd00e9 => 'Отправка';

  @override
  String get uie84a8faf => 'Доставлено';

  @override
  String get uiffb5b7dd => 'Ожидание сохранения у получателя';

  @override
  String get ui4d2c3701 => 'Сообщает, когда кто-то хочет отправить вам файлы';

  @override
  String get ui5be345b4 => 'Показывает файлы во время отправки или получения';

  @override
  String get ui1d2c3b8b => 'Завершённые передачи';

  @override
  String get uif92c11a3 =>
      'Сообщает, когда передача завершилась или не удалась';

  @override
  String get uiae17e2d0 => 'Передачи в реальном времени';

  @override
  String get ui9d70a4 =>
      'Показывает активные передачи в строке состояния в реальном времени';

  @override
  String get ui4f5a851d => 'Фоновые передачи';

  @override
  String get ui8cc7feb0 => 'Не прерывает передачи, пока Zap работает в фоне';

  @override
  String get ui682e977 => 'Другие обновления';

  @override
  String get uid5e1cfac => 'Другие уведомления Zap';

  @override
  String get ui3ecdc898 => 'Идёт передача';

  @override
  String get uid63ab2d5 => 'Передача продолжается в фоне';

  @override
  String get ui9ddc09b => 'Сохранено на этом устройстве';

  @override
  String get uib3eed218 => 'Сохранено на устройстве получателя';

  @override
  String get ui7d00138b => 'Передача на этом устройстве идёт';

  @override
  String get uie51a102 => 'Передача получателю идёт';

  @override
  String get ui8877d311 => 'Откройте Zap, чтобы посмотреть обновление';

  @override
  String ui76965f17(String p0, String p1) {
    return '$p0 хочет отправить вам «$p1»';
  }

  @override
  String get ui2ac7a3f9 => 'Подготовка к приёму';

  @override
  String get uif74cf0e => 'Подготовка передачи';

  @override
  String get uic9854ac => 'Передача отклонена';

  @override
  String get uidb2a1cea => 'Не удалось принять передачу';

  @override
  String get uif7b0257e => 'Не удалось отклонить передачу';

  @override
  String get ui4f748fdf => 'Запрос на передачу';

  @override
  String get ui183bdd3 => 'Откройте Zap, чтобы завершить принятие передачи.';

  @override
  String get ui85d95242 => 'Откройте Zap, чтобы завершить отклонение запроса.';

  @override
  String get uicc29904e =>
      'Не удалось вовремя открыть приложение. Попробуйте поделиться снова.';

  @override
  String get uic5e1f8b =>
      'Прямой Wi-Fi недоступен — используем маршрут через интернет';

  @override
  String get ui126befb6 => 'Авто';

  @override
  String get ui8570d5 => 'Только напрямую';

  @override
  String get uid8ab261d => 'Только через ретранслятор';

  @override
  String get ui7a9b0017 => 'Сохранить оба';

  @override
  String get ui60d134c0 => 'Заменить существующий';

  @override
  String get ui75072687 => 'Пропустить дубликат';

  @override
  String get ui3d54363b => 'Аутентифицированное подключение готово.';

  @override
  String get uie030dc74 => 'Время проверки истекло.';

  @override
  String get ui9dd9ee2a => 'Сбой загрузки по LAN после начала передачи';

  @override
  String get ui28b223a8 => 'Локально';

  @override
  String get uida0f373 => 'Удалённо';

  @override
  String get ui96668938 =>
      'Предпочитать локальное подключение, иначе использовать интернет.';

  @override
  String get ui328845a1 =>
      'Используйте ту же сеть Wi-Fi или точку доступа. Без перехода на интернет.';

  @override
  String get ui2ea7ce3d =>
      'Используйте интернет-подключение, чтобы связаться с другим устройством.';

  @override
  String ui9cbdb4d(String p0, String p1) {
    return 'Не удалось отправить «$p0» пользователю $p1';
  }

  @override
  String ui77b9c131(String p0, String p1) {
    return 'Не удалось получить «$p0» от $p1';
  }

  @override
  String get ui3352afdc => 'Ожидает';

  @override
  String get ui383a8dc6 => 'Ожидает принятия';

  @override
  String get ui41d09a60 => 'Принято';

  @override
  String get ui30e84ec7 => 'Подключение';

  @override
  String get uiabc58ffc => 'Передача';

  @override
  String get uif47b555d => 'Восстановление';

  @override
  String get uiec88aab2 => 'Завершено';

  @override
  String get ui5579c3d4 => 'Сбой';

  @override
  String get uia62b09bc => 'Отменено';

  @override
  String get ui478d190e => 'Не проверено';

  @override
  String get uic89721e5 => 'Проверено';

  @override
  String get uicfc2598b => 'Проверка не пройдена';

  @override
  String get uife5bd142 => 'Проверка пропущена';

  @override
  String get uif7f62b49 => 'Позже';

  @override
  String get ui8614a9ee => 'Включить';

  @override
  String get ui2e823442 => 'Получить';

  @override
  String get uic4e23f84 => 'Показать QR-код';

  @override
  String get ui3bc0e3b7 => 'Отсканируйте для подключения';

  @override
  String get ui3dd0a1d9 =>
      'Выберите файл и отправьте его на другое устройство вашего аккаунта.';

  @override
  String get uie13c6bd0 =>
      'Сначала сканируйте, а файлы выбирайте после того, как устройство найдено.';

  @override
  String get uic0a8e29e => 'Выберите файл и отправьте его одному из контактов.';

  @override
  String get ui2fce5efe =>
      'Пусть ваши устройства быстро сканируют друг друга и подключаются.';

  @override
  String get ui90344cd2 => 'Приём рядом остановлен';

  @override
  String get uib3e104e6 => 'Это устройство больше не видно в локальной сети.';

  @override
  String get uid9b1545a => 'Приём рядом включён';

  @override
  String get uidb25d2e4 =>
      'Это устройство видно в той же локальной сети в течение 15 минут.';

  @override
  String get ui37c9f0fa => 'Через интернет';

  @override
  String get ui6a7bbb34 => 'Добавить друга';

  @override
  String get uiaff0c27f => 'Параметры подключения';

  @override
  String get uiafa6c0a3 => 'Искать снова';

  @override
  String get uib46dd872 => 'Не удалось показать предпросмотр.';

  @override
  String get ui658f3664 => 'Копировать';

  @override
  String get ui173a8def => 'Открыть ссылку';

  @override
  String get ui1ecc4ef9 => 'Не удалось открыть ссылку.';

  @override
  String get ui6d2a6275 =>
      'Текущий черновик будет заменён этим текстом или ссылкой.';

  @override
  String get uiff76963e =>
      'Не удалось подготовить содержимое. Повторите попытку.';

  @override
  String get ui8cffd9d1 => 'Текст или ссылка HTTP/HTTPS';

  @override
  String get uif2d8afbf => 'Выберите получателя';

  @override
  String get ui98bfff6f => 'Подготовка';

  @override
  String get uic9450e48 => 'Ожидание';

  @override
  String get ui299ee3d4 => 'Проверка';

  @override
  String get uied8ccc73 => 'Подготовка защищённого канала';

  @override
  String get ui4a737cc6 => 'Ожидание подтверждения собеседника';

  @override
  String get uib0a79728 => 'Перемещение файлов';

  @override
  String get uic9bf778 => 'Проверка целостности';

  @override
  String get ui6dc68a8b => 'Квитанция доступна в истории';

  @override
  String get ui675d458e => 'Повторите с помощью кнопок действий';

  @override
  String get ui5207cfce => 'Возобновите или отправьте повторно из истории';

  @override
  String get ui59ec076 => 'Чтобы продолжить, нужно обновление.';

  @override
  String get ui5edca568 => 'Приложение обновлено.';

  @override
  String get ui40c424d6 => 'Статус обновления приложения ещё не загружен.';

  @override
  String get ui27b05f68 => 'Проверка обновлений';

  @override
  String get ui825b7695 => 'Требуется обновление';

  @override
  String get uibbbbda26 => 'Перезапустить для обновления';

  @override
  String get ui676409df => 'Доступно обновление';

  @override
  String get ui889579c => 'Не удалось начать обновление';

  @override
  String uib883fc60(String p0) {
    return 'Сбой облачной функции (HTTP $p0)';
  }

  @override
  String get ui4941342a =>
      'Время операции истекло. Проверьте подключение и повторите попытку.';

  @override
  String get uia7c8539 =>
      'Сеть недоступна. Переподключитесь и повторите попытку.';

  @override
  String get ui20fb27c9 =>
      'Нет доступа к хранилищу. Проверьте наличие файла и разрешения.';

  @override
  String get ui79280c61 =>
      'Для продолжения нужно разрешение. Измените настройки доступа.';

  @override
  String get ui7fc42596 =>
      'Сервис временно недоступен. Повторите попытку чуть позже.';

  @override
  String get ui73a78f5c =>
      'Доступ запрещён. Проверьте права аккаунта и повторите попытку.';

  @override
  String get ui4877bc61 => 'Сеанс истёк. Войдите снова и повторите попытку.';

  @override
  String get uib61a81f9 =>
      'Не удаётся связаться с сервисом. Проверьте подключение и повторите попытку.';

  @override
  String get uibaf32f26 =>
      'Сервис сейчас недоступен. Повторите попытку чуть позже.';

  @override
  String get uib3e407d5 =>
      'Обнаружена проблема с сетью. Проверьте подключение и повторите попытку.';

  @override
  String get ui6a8b7280 =>
      'Сервис сейчас недоступен. Повторите попытку чуть позже.';

  @override
  String get ui4670fe76 =>
      'Недопустимые или неподдерживаемые данные. Проверьте и повторите попытку.';

  @override
  String get uif7eb6dc4 => 'Время истекло';

  @override
  String get uiddf203fe => 'В этой сборке обновления недоступны.';

  @override
  String get ui23ca2c1c =>
      'Используйте релизную сборку Shorebird, чтобы проверить обновления в приложении.';

  @override
  String get uia96577a4 => 'Приложение уже обновлено.';

  @override
  String get uib37ba663 => 'Доступно обновление.';

  @override
  String get ui2ea337a6 =>
      'Shorebird пока не сообщает размер патча и ход загрузки.';

  @override
  String get ui429ca228 => 'Обновление загружено.';

  @override
  String ui4f0090fc(String p0) {
    return 'Патч $p0 готов и будет применён после перезапуска.';
  }

  @override
  String get uia7fb6121 =>
      'Перезапустите приложение, чтобы применить загруженный патч.';

  @override
  String get uibe6379ec => 'Загруженное обновление ожидает применения.';

  @override
  String uidd414563(String p0) {
    return 'Патч $p0 готов. Перезапустите приложение, чтобы завершить обновление.';
  }

  @override
  String get ui2aebbf4 =>
      'Перезапустите приложение, чтобы завершить обновление.';

  @override
  String get ui910d6c54 => 'Трассировка стека:';

  @override
  String get uicb4844e6 => 'Отклонить';

  @override
  String get ui744f18ca => 'Принять выбранные';

  @override
  String uia8ce5bdf(String p0) {
    return 'Свободно: $p0';
  }

  @override
  String get ui539307de => 'Загрузки';

  @override
  String get uif8f3c436 => 'Другие файлы';

  @override
  String get ui6749c5ea => 'Введите текст или ссылку.';

  @override
  String get ui403528f5 => 'Текст должен быть не больше 64 КиБ.';

  @override
  String get uibafcdd26 => 'Введите корректную ссылку HTTP или HTTPS.';

  @override
  String get ui93a27e55 => 'Сбой сброса';

  @override
  String get ui743c7de0 => 'Повторите попытку.';

  @override
  String get uib62966b7 => 'Не удалось войти';

  @override
  String get uibb5088ab => 'Не удалось отправить повторно';

  @override
  String get ui5a5fd5d => 'Повторите попытку позже.';

  @override
  String get ui6dc44571 => 'Не удалось обновить';

  @override
  String get uicd97d886 => 'Не удалось зарегистрироваться';

  @override
  String get uia57007d7 => 'Не удалось обновить имя';

  @override
  String get uia636709e => 'Не удалось отправить журналы';

  @override
  String get uiddf4f36b => 'Проверьте доступ к хранилищу и повторите попытку.';

  @override
  String get ui68939bad => 'Не удалось очистить журналы';

  @override
  String get ui96b112a1 => 'Не удалось обновить настройки';

  @override
  String get uif74b459a => 'Не удалось разблокировать пользователя';

  @override
  String get ui433d7a46 => 'Не удалось принять запрос на передачу.';

  @override
  String get uidab04c8e => 'Попробуйте отменить ещё раз.';

  @override
  String get ui111d6118 => 'Не удалось очистить историю';

  @override
  String get uid85891e0 => 'Не удалось удалить элемент';

  @override
  String get ui37b532df => 'Не удалось подготовить повторную отправку';

  @override
  String get ui659e4021 => 'Проверьте наличие файлов и повторите попытку.';

  @override
  String get ui9a1e579f => 'Сбой удалённой передачи';

  @override
  String get ui43abdc9 =>
      'Проверьте подключение и доступность получателя, затем повторите попытку.';

  @override
  String get ui4593fae8 => 'Не удалось найти пользователя';

  @override
  String get ui6631dde3 =>
      'Проверьте email и подключение, затем повторите попытку.';

  @override
  String get ui91d68789 => 'Не удалось выбрать файлы';

  @override
  String get ui2194336e => 'Проверьте доступ к хранилищу и повторите попытку.';

  @override
  String get ui939972b6 => 'Не удалось выбрать папку';

  @override
  String get uif99572e0 =>
      'Проверьте права доступа к папке и повторите попытку.';

  @override
  String get ui6e13cbcb => 'Проверьте подключение и отправьте ещё раз.';

  @override
  String get uiff9fd14e =>
      'Проверьте доступность получателя и повторите попытку.';

  @override
  String get ui5f8d9a4a =>
      'Не удалось начать передачу рядом. Повторите попытку.';

  @override
  String get uia79b77ff =>
      'Не удаётся связаться с целевым устройством. Повторите попытку чуть позже.';

  @override
  String get ui55c5943a => 'Сбой передачи рядом';

  @override
  String get uiebb598e8 =>
      'Убедитесь, что оба устройства в одной сети, и повторите попытку.';

  @override
  String get ui5dd76094 =>
      'Произошла непредвиденная ошибка. Команда уже уведомлена.';

  @override
  String get ui14515e31 => 'Неизвестное устройство';

  @override
  String get uicc810ae4 => 'Поделиться скопированной ссылкой';

  @override
  String get ui27e1123 => 'Поделиться скопированным текстом';

  @override
  String get ui4b0fd830 => 'Нажмите ×, чтобы закрыть';

  @override
  String get uibbd12f21 => 'Прямая отправка между устройствами';

  @override
  String get uib71d4612 =>
      'Выберите фото, видео или папки, чтобы отправить их напрямую на устройства рядом или друзьям.';

  @override
  String get uicb7a044f => 'Виден друзьям';

  @override
  String get uidbaec539 => 'Скрыт — нажмите, чтобы стать видимым';

  @override
  String get uia9789e95 => 'Обновление Zap';

  @override
  String get ui642d8934 => 'Проверка обновлений';

  @override
  String get uiedd06259 => 'Версия недоступна';

  @override
  String ui1609c444(String p0) {
    return 'Текущая версия: $p0';
  }

  @override
  String get ui6f2c7466 => 'Продолжая, вы соглашаетесь с нашей';

  @override
  String get ui2526541f => 'Политикой конфиденциальности';

  @override
  String get uid63843d4 => 'Передача со скоростью света';

  @override
  String get uic47c37c8 => 'Офлайн';

  @override
  String get uid0efcbee => 'Принять все';

  @override
  String get ui60937e5e => 'Отклонить все';

  @override
  String get uiccc53ed6 => 'Убрать из избранного';

  @override
  String get ui7c6c19ed => 'В избранное';

  @override
  String ui75995d2b(String p0) {
    return '$p0 · Ожидает';
  }

  @override
  String get uic197c7e2 => 'Пропустить';

  @override
  String get ui1742fd3e => 'MacBook Pro';

  @override
  String get ui8d5a8c84 => 'Готов к приёму';

  @override
  String get uif3e05a2c => 'Pixel 9 Алекса';

  @override
  String get ui5f1c1daf => 'Та же сеть Wi-Fi';

  @override
  String get uib8b931bf => 'Vacation_RAW';

  @override
  String get uiaed3c5d8 => '48 файлов · 4,8 ГБ';

  @override
  String get uia36eb1db => 'Project_Film_4K.mov';

  @override
  String get uifb771552 => 'ProRes · 8,2 ГБ';

  @override
  String get uie427b7c => 'Сквозная проверка';

  @override
  String get ui959e38be => 'Код безопасности:';

  @override
  String get uic02ae80 => 'Передачи не покидают вашу локальную сеть';

  @override
  String get ui694c5671 => '58 МБ/с';

  @override
  String get uibdaa9426 => '3,2 ГБ из 4,5 ГБ';

  @override
  String get uife5eef91 => 'Осталось 18 с';

  @override
  String get uia143683f =>
      'Ваш аккаунт, профиль и метаданные передач будут удалены навсегда. Введите DELETE, чтобы разблокировать последнее действие.';

  @override
  String get ui819f3fe => 'Ваши данные';

  @override
  String get uib307f160 =>
      'Создайте пакет с настройками аккаунта и статистикой метаданных передач.';

  @override
  String uic748bef3(String p0) {
    return 'Последний запрос: $p0';
  }

  @override
  String get uib10d4f4e =>
      'После удаления аккаунта восстановить его будет невозможно.';

  @override
  String get uia620b366 => 'Вопросы или запросы данных?';

  @override
  String get ui3d2097b4 => 'Первоначальная настройка';

  @override
  String get ui32e60e16 => 'Закончу позже';

  @override
  String get uib281961f => 'Что ещё попробовать';

  @override
  String get ui603ef3f7 => 'Активность и хранилище';

  @override
  String get ui6a180d15 => 'Управление файлами';

  @override
  String uif8c2e14f(String p0, String p1) {
    return 'Zap передал $p0 за $p1 передач.';
  }

  @override
  String get ui7ca39490 => 'Все системы работают';

  @override
  String get ui77006e3e => 'Конфигурация системы';

  @override
  String get ui884edc85 => 'Вы готовы мгновенно отправлять и получать файлы.';

  @override
  String get ui72bb6e29 =>
      'Предоставьте нужные разрешения ниже, чтобы включить отправку рядом.';

  @override
  String ui917dae9(String p0, String p1) {
    return 'Настроено $p0 из $p1';
  }

  @override
  String get ui7da450dc =>
      'Выберите, как Zap прокладывает маршрут подключения, и настройте свои серверы STUN/TURN.';

  @override
  String get uie352a53a => 'Сворачивать в трей';

  @override
  String get uief198661 => 'Закрыть приложение';

  @override
  String get uib4bb78d9 => 'Выбрать аватар';

  @override
  String get ui6e3c0713 => 'Выбрать цвет фона';

  @override
  String get uif9528907 =>
      'Системное разрешение управляется отдельно от трёх категорий оповещений ниже.';

  @override
  String get ui97c1cc57 =>
      'Системные уведомления сейчас заблокированы, поэтому эти настройки начнут действовать после восстановления разрешения.';

  @override
  String get ui83fd046f => 'Видимость в поиске по email';

  @override
  String get ui1fc1a882 => 'Заблокированные пользователи';

  @override
  String get ui4a4ae4ba => 'Сейчас никто не заблокирован.';

  @override
  String get uic2c76cb1 => 'Изменить';

  @override
  String get ui138f40b0 => 'Обзор файлов';

  @override
  String get ui43efba47 => 'Выберите фото, видео, документы или архивы';

  @override
  String get uif4acc73a => 'Готово к выбору получателя';

  @override
  String get ui74a0ae7 => 'Соберите очередь отправки';

  @override
  String uid7a29917(String p0) {
    return 'У файлов ($p0) нет пути. Удалите или замените их перед отправкой.';
  }

  @override
  String get ui13d0aec => '0 файлов · 0 КБ';

  @override
  String uic4eeaa73(String p0, String p1) {
    return 'Готово: $p0 | $p1';
  }

  @override
  String get ui3bef723f => 'Нет подробностей';

  @override
  String get ui72a02209 => 'Медиафайлы не найдены';

  @override
  String get ui927aaf9a => 'Не удалось воспроизвести видео';

  @override
  String get uibcade02b => 'Статистика';

  @override
  String ui3826ddde(String p0) {
    return 'Выбрано: $p0';
  }

  @override
  String get ui2124c3c5 => 'Объём за 7 дней';

  @override
  String uidfa4f7c7(String p0) {
    return 'Макс.: $p0';
  }

  @override
  String get uibba2a3f0 => 'Показать';

  @override
  String get uiade3b28d => 'Удалить файл и запись в истории';

  @override
  String uiece34790(String p0, String p1) {
    return '$p0 • $p1 файл';
  }

  @override
  String get ui8300979f => 'Сводка по набору';

  @override
  String get uiee83229e => 'Сводка передачи';

  @override
  String get uic5f11e28 => 'Передача успешна';

  @override
  String get ui1b927d2 => 'Отправлено:';

  @override
  String get ui72ad2498 => 'Получено от:';

  @override
  String get uib4a5eeab => 'Сканирование камерой недоступно';

  @override
  String get ui4bc33d06 =>
      'Введите код подключения, показанный на другом устройстве, чтобы выполнить сопряжение и отправить файлы.';

  @override
  String get ui21350d43 => 'Соединение установлено';

  @override
  String get uicba1427f => 'Сканирование QR-кода подключения…';

  @override
  String get uid781bc61 => 'Пока не удаётся показать ваш код';

  @override
  String get ui9391d555 =>
      'Завершаем настройку этого устройства. Повторите попытку чуть позже.';

  @override
  String get ui90a7e9cd =>
      'Войдите в Zap, чтобы устройства рядом могли убедиться, что это действительно вы.';

  @override
  String ui7d564449(String p0) {
    return 'Устройство: $p0';
  }

  @override
  String ui58007d04(String p0) {
    return 'Пользователь: $p0';
  }

  @override
  String get uifd349395 => 'Сейчас нет доступных устройств рядом';

  @override
  String get ui5808e843 => 'Локально рядом';

  @override
  String get ui5c29b1fb => 'Друзья не найдены';

  @override
  String ui1cae4d3b(String p0) {
    return 'Автоматически принято от $p0 — передача начинается';
  }

  @override
  String ui6199fa64(String p0) {
    return 'Перед отправкой сверьте этот код с $p0.';
  }

  @override
  String ui5455f616(String p0) {
    return 'Попросите $p0 подтвердить этот код, прежде чем получать файлы.';
  }

  @override
  String ui4289de6b(String p0) {
    return 'Остановить $p0 сейчас? Частично переданные данные будут удалены, а передача не возобновится.';
  }

  @override
  String get uif174705b => 'Включить обновления в строке состояния';

  @override
  String get ui1d350ed9 =>
      'Следите за ходом передачи файлов в реальном времени прямо в строке состояния и постоянных уведомлениях.';

  @override
  String get ui4da23db0 => 'Сначала получатель, затем файлы';

  @override
  String get uib7833b1d => 'Сначала выберите файлы, затем — куда их отправить.';

  @override
  String get ui5ba40b6c =>
      'Выберите, как другие устройства должны отправлять файлы на это устройство.';

  @override
  String get ui9a76fea7 => 'Активные передачи';

  @override
  String get ui4e66f4c5 => 'Нет доступных получателей';

  @override
  String get ui18f82bd3 =>
      'Подключите оба устройства к одной сети Wi-Fi или точке доступа и откройте Zap. Локальный режим не переключается на интернет.';

  @override
  String get uid3ffc33f =>
      'Подключите оба устройства к интернету и откройте Zap. Добавьте друга или отсканируйте его QR-код для подключения.';

  @override
  String get ui76d1b7d7 =>
      'Откройте Zap на другом устройстве. Используйте ту же сеть Wi-Fi для локального подключения или добавьте друга, чтобы отправлять через интернет.';

  @override
  String get ui8fd4cc07 => 'Недавние действия';

  @override
  String get uia475d9f3 => 'Показать все';

  @override
  String get ui1b4eb2a => 'Автоматически (рекомендуется)';

  @override
  String get ui3e142d5e => 'Текст';

  @override
  String get ui8e08e589 => 'Ссылка';

  @override
  String ui7e289577(String p0, String p1) {
    return 'Файл $p0 из $p1';
  }

  @override
  String get uide98eb3e => 'Не удалось показать этот экран:';

  @override
  String get uif1c67ab1 => 'Сохранить в';

  @override
  String get uief87c8fb => 'Если файл уже существует';

  @override
  String get uic6e4fcbf =>
      'Для будущих запросов будут использоваться сохранённая папка и правило для дубликатов.';

  @override
  String ui3f51462b(String p0) {
    return 'Выбранный размер: $p0';
  }

  @override
  String get ui823681e8 => 'Файлы для получения';

  @override
  String uie7855fa0(String p0, String p1) {
    return 'Выбрано $p0/$p1';
  }

  @override
  String uic75b62f6(String p0, String p1) {
    return 'Файлов: $p0 · $p1';
  }

  @override
  String get ui52f50eae => 'Главная';

  @override
  String get ui6de87ae9 => 'Слабый';

  @override
  String get ui82fa0d53 => 'Средний';

  @override
  String get ui7a8c7df8 => 'Хороший';

  @override
  String get uidad409a => 'Надёжный';

  @override
  String get ui1b9ae0bb => 'English';

  @override
  String get ui6afed25 => 'Тёплая светлая тема «пергамент»';

  @override
  String get ui55e3ba2f => 'Глубокая тёмная тема «уголь»';

  @override
  String get uif6fe6860 => 'Чистый чёрный OLED';

  @override
  String get ui6a4179d8 => 'Дополнительные разрешения не нужны';

  @override
  String get ui3966b4e5 =>
      'Это устройство может показывать оповещения Zap без отдельного запроса на уведомления.';

  @override
  String get ui59a6ebea => 'Уведомления включены';

  @override
  String get uiab0ffc47 =>
      'Оповещения о передачах на этом устройстве включены.';

  @override
  String get uibdb15edc => 'Уведомления выключены';

  @override
  String get ui81aead6b =>
      'Включите их, чтобы получать запросы на передачу и оповещения о ходе.';

  @override
  String get ui3fe0ca70 => 'Заблокировано в системных настройках';

  @override
  String get uiea76c8ab =>
      'Откройте системные настройки, чтобы снова включить уведомления.';

  @override
  String get ui79d04770 => 'Открыть историю';

  @override
  String get ui4e4885ac => 'Открыть квитанцию';

  @override
  String get ui5353e207 => 'Передача Zap';

  @override
  String get uid48ce16f => 'Подготовка к приёму…';

  @override
  String get uid6a53243 => 'Требуется действие на этом устройстве';

  @override
  String get ui67dde974 => 'Входящий запрос';

  @override
  String get ui444dd63a => 'Подготовка к отправке';

  @override
  String get ui349f4172 => 'Исходящая передача';

  @override
  String get uie6cbf045 => 'Подключение к отправителю';

  @override
  String get ui980aa8d3 => 'Подключение к получателю';

  @override
  String get ui1c282c33 => 'Принято. Ожидание отправителя';

  @override
  String get ui92a54e06 => 'Ожидание одобрения';

  @override
  String get ui38be57e4 => 'Получение на этом устройстве';

  @override
  String get ui5d93a339 => 'Отправка получателю';

  @override
  String get ui6e0a640c => 'Возобновление получения';

  @override
  String get uif4f6d601 => 'Возобновление отправки';

  @override
  String get uid285f18e => 'Сохранение на этом устройстве';

  @override
  String get uia613a292 => 'Ожидание подтверждения сохранения от получателя';

  @override
  String get ui652ef2f5 => 'Завершение получения';

  @override
  String get ui4a9494b6 => 'Завершение отправки';

  @override
  String get ui699ef19 => 'Передача завершена';

  @override
  String get ui36df4431 => 'Существующий файл сохранён на этом устройстве';

  @override
  String get ui3bd2fc46 => 'Получатель оставил существующий файл';

  @override
  String get uia5d944ca => 'Передача пропущена';

  @override
  String get uia16b60bf => 'Не удалось сохранить на этом устройстве';

  @override
  String get ui1cd10190 => 'Получателю не удалось сохранить файл';

  @override
  String get ui5290260f => 'Передача остановлена';

  @override
  String get uid95075eb => 'Обновление передачи';

  @override
  String get ui9e437c74 => 'В очереди';

  @override
  String get ui86e0e3ee => 'Завершение';

  @override
  String get uiSidebarExpand => 'Развернуть боковую панель';

  @override
  String get uiSidebarCollapse => 'Свернуть боковую панель';

  @override
  String get uiManageSavedDevice => 'Управление сохранённым устройством';

  @override
  String get uiRemoveSavedDevice => 'Удалить сохранённое устройство';

  @override
  String uiQueuePosition(String p0) {
    return 'Очередь №$p0';
  }

  @override
  String get uiaf34335c => 'Интернет';

  @override
  String get ui62fda38d => 'Способ подключения';

  @override
  String get ui4b91d34b => 'Использовать интернет';

  @override
  String get uic5f1f3fb => 'Рядом, когда возможно, иначе через интернет.';

  @override
  String get ui982b5338 =>
      'Только та же сеть Wi-Fi или точка доступа. Интернет не нужен.';

  @override
  String get ui1b5b590f => 'Работает везде, где оба устройства в сети.';

  @override
  String get uie99bd022 => 'Поиск устройств…';

  @override
  String get uie3f24339 =>
      'Откройте Zap на другом своём устройстве или добавьте друга.';

  @override
  String get uife31b3f8 =>
      'Откройте Zap на устройстве в той же сети Wi-Fi или точке доступа.';

  @override
  String get ui13820c38 =>
      'Добавьте друга или отсканируйте его QR-код для подключения.';

  @override
  String get uifd8a0849 =>
      'Всё, что вы отправляете и получаете, появится здесь.';

  @override
  String uif61870e7(String p0) {
    return 'Передач в процессе: $p0';
  }

  @override
  String get ui502b7d7a => 'Не закрывайте Zap до завершения';

  @override
  String get ui1aed6aaa =>
      'iOS приостанавливает передачи примерно через 30 секунд после выхода из приложения.';

  @override
  String get ui5d0f1e01 => 'Перетащите файлы для отправки';

  @override
  String get ui32d7a557 => 'Пропущено';

  @override
  String get uif050c067 => 'Отклонено';

  @override
  String get uid29421ef => 'Ничего не найдено';

  @override
  String get uic7dd223e => 'Нет результатов по вашему запросу или фильтрам.';

  @override
  String get ui240d53c9 => 'Сбросить фильтры';

  @override
  String get ui4c107cc7 => 'Поиск по более старым передачам…';

  @override
  String get uie7c0775e => 'Сегодня';

  @override
  String get ui93ae68c7 => 'Вчера';

  @override
  String get uif0a1b2c3 => 'Выберите папку для отправки';

  @override
  String ui3c9d5e71(String p0) {
    return 'Пропущено нечитаемых элементов: $p0';
  }

  @override
  String ui7a2e4b90(String p0) {
    return 'Сканирование папки… файлов: $p0';
  }

  @override
  String get uid4e6f803 =>
      'Делитесь со своими устройствами и друзьями через интернет.';

  @override
  String get uiSenderCancelled => 'Отправитель отменил';

  @override
  String get uiChooseReceiveFolder =>
      'Выберите, куда сохранять полученные файлы';

  @override
  String get uiVerifyEmailPending =>
      'Ещё не подтверждено. Откройте ссылку в письме, которое мы отправили, и проверьте снова. Это может занять минуту, поэтому загляните и в папку «Спам».';

  @override
  String get uiVerifyEmailWrongAddress => 'Неверный адрес?';

  @override
  String get uiVerifyEmailUseDifferent => 'Использовать другой email';

  @override
  String get uiTransferSendingNow => 'Отправка…';

  @override
  String get uiTransferReceivingNow => 'Получение…';

  @override
  String get uiTransferSending => 'Отправка';

  @override
  String get uiTransferReceiving => 'Получение';

  @override
  String uiTransferTimeLeft(String p0) {
    return 'Осталось около $p0';
  }

  @override
  String uiTransferToTarget(String p0) {
    return 'Для $p0';
  }

  @override
  String uiTransferFromTarget(String p0) {
    return 'От $p0';
  }

  @override
  String get uiTransferWaitingForSender => 'Ожидание отправителя';

  @override
  String uiTransferWaitingForNamed(String p0) {
    return 'Ожидание отправки от $p0';
  }

  @override
  String get uiTransferFailedSendHint =>
      'Соединение прервалось до завершения файла. Его можно отправить повторно из истории.';

  @override
  String get uiTransferFailedReceiveHint =>
      'Соединение прервалось до завершения файла. Попросите отправителя отправить его ещё раз.';

  @override
  String get uiTargetNearbyDevice => 'Устройство рядом';

  @override
  String get uiTargetOnYourNetwork => 'В вашей сети';

  @override
  String get uiTargetCloseBy => 'Рядом';

  @override
  String get uiTargetOpenZapOnDevice => 'Откройте Zap на этом устройстве';

  @override
  String get uiTargetOnYourWifi => 'В вашей сети Wi-Fi';

  @override
  String get uiTargetNotFoundNearby => 'Пока не найдено рядом';

  @override
  String get uiTargetOverInternet => 'Через интернет';

  @override
  String get uiTargetOfflineRequest => 'Офлайн · получит запрос';

  @override
  String get uiTargetFriendFallback => 'Друг';

  @override
  String get uiTargetRoleMyDevice => 'Моё устройство';

  @override
  String get uiTargetAvailable => 'Доступно';

  @override
  String get uiModeAutoSummary =>
      'Подключается автоматически: рядом, когда возможно, иначе через интернет.';

  @override
  String get uiHotspotHelpLink => 'Нет Wi-Fi? Используйте точку доступа';

  @override
  String get uiHotspotHelpTitle => 'Отправка без Wi-Fi';

  @override
  String get uiHotspotHelpIntro =>
      'Точка доступа одного телефона может стать сетью. Тогда Zap передаёт файлы напрямую между двумя устройствами.';

  @override
  String get uiHotspotStepTurnOn =>
      'На одном телефоне включите точку доступа в настройках.';

  @override
  String get uiHotspotStepJoin =>
      'На другом устройстве подключитесь к Wi-Fi этой точки доступа.';

  @override
  String get uiHotspotStepOpen =>
      'Откройте Zap на обоих. Другое устройство появится в разделе «Рядом».';

  @override
  String get uiHotspotHelpNoData =>
      'Файлы, отправленные так, не расходуют мобильный трафик.';

  @override
  String get uiHotspotHelpDone => 'Понятно';

  @override
  String uiPickerNoMatches(String p0) {
    return 'Никто не найден по запросу «$p0»';
  }

  @override
  String get uiFileCountOne => '1 файл';

  @override
  String uiFileCountMany(String p0) {
    return 'Файлов: $p0';
  }

  @override
  String uiFilesQueuedOne(String p0) {
    return '1 файл в очереди для $p0.';
  }

  @override
  String uiFilesAddedOne(String p0) {
    return 'Добавлен 1 файл из $p0.';
  }

  @override
  String get uiDuplicatesSkippedOne => 'Пропущен 1 дубликат';

  @override
  String get uiMissingPathOne =>
      'У 1 файла нет пути. Удалите или замените его перед отправкой.';

  @override
  String get uiPickerNoOneYet => 'Пока некому отправить';

  @override
  String get uiSelectionDirectPicks => 'Выбранные файлы';

  @override
  String get uiSelectionRootFolder => 'Корневая папка';

  @override
  String get uiCancelAll => 'Отменить все';

  @override
  String get uiCancelAllTitle => 'Отменить все передачи?';

  @override
  String uiCancelAllBody(String p0) {
    return 'Будут остановлены активные передачи: $p0.';
  }

  @override
  String uiTransferBytesOf(String p0, String p1) {
    return '$p0 из $p1';
  }

  @override
  String uiFriendInternetLimitNote(String p0) {
    return 'Друзья могут получить через интернет до $p0 за одну отправку. Ваши устройства принимают больше.';
  }

  @override
  String get uiDropToAddFiles => 'Перетащите, чтобы добавить файлы';

  @override
  String get uiBrowseOrDropFiles =>
      'Перетащите файлы сюда или выберите фото, видео, документы или архивы';

  @override
  String get uiUndo => 'Отменить';

  @override
  String get uiSelectionClearedOne => 'Из выбора удалён 1 файл';

  @override
  String uiSelectionClearedMany(String p0) {
    return 'Из выбора удалено файлов: $p0';
  }

  @override
  String uiDurationSeconds(String p0) {
    return '$p0 с';
  }

  @override
  String uiDurationMinutes(String p0) {
    return '$p0 мин';
  }

  @override
  String uiDurationHours(String p0) {
    return '$p0 ч';
  }

  @override
  String uiNavItemWithCount(String p0, String p1) {
    return '$p0, новых: $p1';
  }

  @override
  String get uiSignOut => 'Выйти';

  @override
  String get uiHandleRules =>
      'Имя пользователя может содержать только буквы, цифры и подчёркивания (3–20 символов)';

  @override
  String get uiHandleAvailable => 'Доступно';

  @override
  String get uiHandleTaken => 'Это имя уже занято';

  @override
  String get uiHandleCheckFailed =>
      'Не удалось проверить доступность. Попробуйте ещё раз.';

  @override
  String get uiRestartApp => 'Перезапустить приложение';

  @override
  String get uiZapUser => 'Пользователь Zap';

  @override
  String get uiSetupFilesReady => 'Выбор файлов готов к работе.';

  @override
  String get uiSetupNoSetupNeeded => 'Настройка не нужна';

  @override
  String get uiSetupCameraWeb =>
      'Браузер запросит доступ к камере при сканировании.';

  @override
  String get uiSetupCameraReady => 'Уже выглядит солидно!';

  @override
  String get uiSetupNearbyTitle => 'Обмен поблизости';

  @override
  String get uiSetupNearbyReady => 'Zap может находить телефоны рядом с вами.';

  @override
  String get uiSetupNotificationsReady => 'Уведомления о передаче включены!';

  @override
  String uiSetupTimeSeconds(String p0) {
    return '~ $p0 с';
  }

  @override
  String get uiChecklistAllActive => 'Всё работает!';

  @override
  String get uiChecklistHalfway => 'Больше половины готово!';

  @override
  String get uiChecklistGreatStart => 'Отличное начало! Продолжайте.';

  @override
  String get uiChecklistAlreadyDone => 'Уже сделано';

  @override
  String get uiSaveFolderIos =>
      'Сохранение в папку документов приложения (управляется iOS)';

  @override
  String get uiSaveFolderAndroid =>
      'Сохранение в Downloads/Zap (управляется Android)';

  @override
  String get uiChooseDefaultReceiveFolder =>
      'Выберите папку для получения по умолчанию';

  @override
  String get uiSaveFolderWeb => 'Загрузки сохраняет браузер.';

  @override
  String get uiAnalyticsTitle => 'Помогите улучшить продукт';

  @override
  String get uiAnalyticsSubtitle =>
      'Делиться анонимными данными о подключении и производительности';

  @override
  String get uiUpdatePreferenceSaveFailed =>
      'Не удалось сохранить настройку обновлений. Попробуйте ещё раз.';

  @override
  String get uiDiscoveryOn => 'Теперь вас можно найти по имени пользователя';

  @override
  String get uiDiscoveryOff => 'Поиск по имени пользователя отключён';

  @override
  String get uiVisibilityUpdated => 'Видимость обновлена';

  @override
  String get uiFriendRequestsOn => 'Запросы в друзья включены';

  @override
  String get uiFriendRequestsOff => 'Запросы в друзья отключены';

  @override
  String get uiPresenceOnline => 'Друзья видят вас в сети';

  @override
  String get uiPresenceOffline => 'Теперь вы не в сети для других';

  @override
  String get uiTurnOnNotifications => 'Включить уведомления';

  @override
  String get uiOpenSystemSettings => 'Открыть настройки системы';

  @override
  String get uiNoDevicesFound => 'Устройства не найдены';

  @override
  String get uiFriendRequestSent => 'Запрос отправлен';

  @override
  String get uiFriendRequestReceived => 'Получен запрос';

  @override
  String get uiNoPendingRequests => 'Нет ожидающих запросов';

  @override
  String get uiNoPendingRequestsBody => 'Новые запросы появятся здесь.';

  @override
  String get uiAddFirstFriend => 'Добавьте первого друга';

  @override
  String get uiAddFirstFriendBody =>
      'Делитесь файлами через интернет с теми, кому доверяете.';

  @override
  String uiIncomingRequestFrom(String p0) {
    return 'Входящий запрос • $p0';
  }

  @override
  String get uiRemoveSavedDeviceTitle => 'Удалить сохранённое устройство?';

  @override
  String uiRemoveSavedDeviceBody(String p0, String p1) {
    return 'Удалить «$p0» из списка устройств? Оно появится снова, если открыть Zap на этом устройстве.\n\nПоследняя активность: $p1';
  }

  @override
  String get uiSavedDeviceRemoved => 'Сохранённое устройство удалено';

  @override
  String get uiRemoveDeviceFailed =>
      'Не удалось удалить устройство. Попробуйте ещё раз.';

  @override
  String uiSentToPeer(String p0) {
    return 'Отправлено: $p0';
  }

  @override
  String uiReceivedFromPeer(String p0) {
    return 'Получено от: $p0';
  }

  @override
  String get uiDismissPreview => 'Закрыть предпросмотр';

  @override
  String get uiCategoryMusicAudio => 'Музыка и аудио';

  @override
  String get uiCategoryDocuments => 'Документы';

  @override
  String get uiCategoryArchives => 'Архивы';

  @override
  String get uiTransferWasCancelled => 'Передача отменена.';

  @override
  String get uiTransferFailedToComplete => 'Не удалось завершить передачу.';

  @override
  String get uiInvalidQrCode => 'Недействительный QR-код';

  @override
  String get uiFileSendFailed => 'Не удалось отправить файл';

  @override
  String get uiNoNotificationsYet => 'Уведомлений пока нет';

  @override
  String get uiNoNotificationsBody =>
      'Здесь появятся обновления передач и запросы в друзья.';

  @override
  String uiAlertSettingOn(String p0) {
    return '$p0: вкл.';
  }

  @override
  String uiAlertSettingOff(String p0) {
    return '$p0: выкл.';
  }

  @override
  String get uiGreetingAnonymous => 'Привет';

  @override
  String uiGreetingNamed(String p0) {
    return 'Привет, $p0';
  }

  @override
  String get uiKeychainError =>
      'Zap не удалось получить доступ к защищённой связке ключей. Установите последнюю версию для Mac и разрешите доступ к связке ключей macOS, если появится запрос.';

  @override
  String get uiDesktopUpdateTitle => 'Обновления приложения';

  @override
  String get uiDesktopUpdatePreference => 'Настройка обновлений';

  @override
  String get uiDesktopUpdateManual => 'Только вручную';

  @override
  String get uiDesktopUpdateNotify => 'Сообщать при запуске';

  @override
  String get uiDesktopUpdateAutomatic =>
      'Устанавливать автоматически при запуске';

  @override
  String get uiDesktopUpdateCheck => 'Проверить обновления';

  @override
  String get uiDesktopUpdateInstall => 'Установить и перезапустить';

  @override
  String get uiDesktopUpdateCancel => 'Отменить ожидающее обновление';

  @override
  String get uiDesktopUpdateDescription =>
      'Пока Zap запущен, проверка повторяется каждые 6 часов. Обновления ждут завершения активных передач.';

  @override
  String get uiDesktopUpdateManualDescription =>
      'Zap проверяет, только когда вы выбираете «Проверить обновления». Установка ждёт завершения активных передач.';

  @override
  String get uiDesktopUpdateUnconfigured =>
      'В этой сборке обновления недоступны. Установите официальную версию.';

  @override
  String get uiDesktopUpdateAvailableTitle => 'Доступно обновление Zap';

  @override
  String uiDesktopUpdateAvailableBody(String p0) {
    return 'Zap $p0 готов. Откройте Настройки → Обновления приложения, чтобы установить.';
  }

  @override
  String get uiDesktopUpdateIdle => 'Проверьте, когда будете готовы.';

  @override
  String get uiDesktopUpdateChecking => 'Проверка обновлений…';

  @override
  String get uiDesktopUpdateCurrent => 'У вас последняя версия.';

  @override
  String uiDesktopUpdateVersionAvailable(String p0) {
    return 'Доступна версия $p0.';
  }

  @override
  String uiDesktopUpdateDownloading(String p0) {
    return 'Загрузка обновления… $p0%';
  }

  @override
  String get uiDesktopUpdateWaiting =>
      'Обновление загружено. Ждём завершения передач перед перезапуском.';

  @override
  String get uiDesktopUpdateInstalling =>
      'Установка обновления. Zap откроется снова…';

  @override
  String get uiDesktopUpdateReadOnly =>
      'Переместите Zap в папку «Программы» с правом записи и повторите обновление.';

  @override
  String get uiDesktopUpdateFailed =>
      'Не удалось завершить обновление. Проверьте подключение и попробуйте ещё раз.';

  @override
  String get uiChecklistGetStarted => 'Давайте всё настроим!';

  @override
  String get uiThemeMatchDevice => 'Как на устройстве';

  @override
  String get uiThemeMatchDeviceHint => 'Светлая или тёмная, как на устройстве';

  @override
  String get uiLanguageMatchDevice => 'Язык устройства';

  @override
  String get uiRiskyFilesWarning =>
      'Некоторые файлы могут запускать код на вашем устройстве (например, .apk или .exe). Принимайте их, только если доверяете отправителю.';

  @override
  String uiTransferFromSender(String p0) {
    return 'От $p0';
  }

  @override
  String uiAlwaysAcceptFrom(String p0) {
    return 'Всегда принимать от $p0';
  }

  @override
  String get uiSomeone => 'Кто-то';

  @override
  String get uiThisFriend => 'этот друг';

  @override
  String get uiDeclineFailed => 'Не удалось отклонить запрос';

  @override
  String get uiShareUsageDataTitle => 'Передавать данные об использовании?';

  @override
  String get uiShareUsageDataBody =>
      'Анонимные отчёты о сбоях и статистика использования помогают нам исправлять ошибки. Ваши файлы никогда не включаются. Это можно изменить в любой момент в настройках.';

  @override
  String get uiNotNow => 'Не сейчас';

  @override
  String get uiAllow => 'Разрешить';

  @override
  String get uiOpenWithDefaultApp => 'Открыть в приложении по умолчанию';

  @override
  String get uiSendWithAnotherApp => 'Отправить через другое приложение';

  @override
  String get uiSendRequest => 'Отправить запрос';

  @override
  String get uiResendMessageCopied =>
      'Сообщение скопировано. Вставьте его и отправьте отправителю.';

  @override
  String get uiCopyResendRequest => 'Скопировать запрос на повторную отправку';

  @override
  String uiResendRequestNamed(String p0, String p1) {
    return '$p0, файл «$p1» не дошёл до меня полностью. Можете отправить его ещё раз? Zap продолжит с того места, где остановился.';
  }

  @override
  String uiResendRequestUnnamed(String p0) {
    return 'Файл «$p0» не дошёл до меня полностью. Можете отправить его ещё раз? Zap продолжит с того места, где остановился.';
  }

  @override
  String uiAskNameToSendAgain(String p0) {
    return 'Попросите $p0 отправить его ещё раз.';
  }

  @override
  String get uiConnectionDroppedBeforeFinish =>
      'Соединение прервалось до завершения этого файла.';

  @override
  String get uiStalled => 'Остановлено';

  @override
  String get uiCalculating => 'Расчёт…';

  @override
  String get uiBulkRemovedOne => '1 удалён из истории';

  @override
  String uiBulkRemovedOther(String p0) {
    return 'Удалено из истории: $p0';
  }

  @override
  String uiBulkRemovedFailed(String p0, String p1) {
    return 'Удалено: $p0, не удалось: $p1';
  }

  @override
  String get uiBulkSkippedOne =>
      'Пропущен 1: файла больше нет на этом устройстве';

  @override
  String uiBulkSkippedOther(String p0) {
    return 'Пропущено: $p0. Файлов больше нет на этом устройстве';
  }

  @override
  String get uiSearchHistory => 'Поиск по истории';

  @override
  String get uiSharedStat => 'Передано';

  @override
  String get uiFileKindImage => 'Изображение';

  @override
  String get uiFileKindVideo => 'Видео';

  @override
  String get uiFileKindDocument => 'Документ';

  @override
  String get uiFileKindArchive => 'Архив';

  @override
  String get uiFileKindFile => 'Файл';

  @override
  String get uiSelect => 'Выбрать';

  @override
  String get uiReview => 'Проверить';

  @override
  String get uiWaitingForYourDecision => 'Ожидает вашего решения';

  @override
  String get uiLocalConnectionUnavailableDetail =>
      'Локальное соединение недоступно. Выберите устройство поблизости в той же сети Wi-Fi или используйте интернет.';

  @override
  String get uiCouldNotSignOut => 'Не удалось выйти. Попробуйте ещё раз.';

  @override
  String get uiAddFriendCodeOnlyId =>
      'В этом коде есть только ID. Попросите человека поделиться своим @именем и найдите его здесь.';

  @override
  String get uiAddFriendScanMismatch =>
      'Этот человек не совпадает с отсканированным кодом. Запрос не отправлен.';

  @override
  String uiAddPersonTitle(String p0) {
    return 'Добавить $p0?';
  }

  @override
  String get uiAddPersonBody =>
      'Zap отправит этому человеку запрос в друзья. Убедитесь, что это нужный человек.';

  @override
  String get uiFriendCodeScanHint =>
      'Это код друга. Чтобы добавить друзей, используйте «Найти людей».';

  @override
  String get uiTorchOff => 'Выключить фонарик';

  @override
  String get uiTorchOn => 'Включить фонарик';

  @override
  String get uiShareConnectionLink => 'Поделиться ссылкой для подключения';

  @override
  String get uiQrConnectLabel => 'QR-код для подключения к этому устройству';

  @override
  String uiInternetLimitBanner(String p0) {
    return 'Больше $p0: отправляйте по Wi-Fi или на устройство поблизости, иначе через интернет передача не удастся.';
  }

  @override
  String uiStorageNoSpace(String p0) {
    return 'Недостаточно места в $p0: выберите другую папку.';
  }

  @override
  String uiStorageCannotSave(String p0) {
    return 'Не удаётся сохранить в $p0: выберите другую папку.';
  }

  @override
  String get uiYou => 'Вы';

  @override
  String get uiAdd => 'Добавить';

  @override
  String get uiYourEmail => 'ваш адрес эл. почты';

  @override
  String get uiAboutLegalese => '© 2026 Авторы Zap';

  @override
  String get uiDeleteConfirmPhrase => 'УДАЛИТЬ';

  @override
  String uiTypePhrase(String p0) {
    return 'Введите $p0';
  }

  @override
  String uiDeleteAccountConfirmBody(String p0) {
    return 'Ваш аккаунт, профиль и метаданные передач будут удалены навсегда. Введите $p0, чтобы разблокировать последнее действие.';
  }
}
