// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Hazel';

  @override
  String get tabToday => '今天';

  @override
  String get tabCalendar => '行事曆';

  @override
  String get tabBookings => '預約';

  @override
  String get tabRoutines => '日常';

  @override
  String get actionCancel => '取消';

  @override
  String get actionDone => '完成';

  @override
  String get actionSave => '儲存';

  @override
  String get actionAdd => '新增';

  @override
  String get actionEdit => '編輯';

  @override
  String get actionDelete => '刪除';

  @override
  String get actionClose => '關閉';

  @override
  String get actionOk => '確定';

  @override
  String get actionSelect => '選擇';

  @override
  String get labelToday => '今天';

  @override
  String get labelTomorrow => '明天';

  @override
  String get labelAllDay => '全天';

  @override
  String get kindEvent => '行程';

  @override
  String get kindMemo => '備忘';

  @override
  String get kindRoutine => '日常';

  @override
  String get kindBooking => '預約';

  @override
  String get kindTask => '待辦';

  @override
  String get badgeProtected => '已保護';

  @override
  String get recurrenceNone => '不重複';

  @override
  String get recurrenceDaily => '每天';

  @override
  String get recurrenceWeekdays => '平日（週一至週五）';

  @override
  String get recurrenceWeekly => '每週';

  @override
  String get recurrenceMonthly => '每月';

  @override
  String get reminderNone => '無';

  @override
  String get reminderAtTime => '開始時提醒';

  @override
  String get reminderFiveMin => '5 分鐘前';

  @override
  String get reminderFifteenMin => '15 分鐘前';

  @override
  String get reminderThirtyMin => '30 分鐘前';

  @override
  String get reminderOneHour => '1 小時前';

  @override
  String get statusConfirmed => '已確認';

  @override
  String get statusPending => '待確認';

  @override
  String get statusCompleted => '已完成';

  @override
  String get statusCancelled => '已取消';

  @override
  String get themeSystem => '跟隨系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get languageSystem => '跟隨系統';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String get sectionTimeline => '時間軸';

  @override
  String get sectionMemos => '備忘錄';

  @override
  String get addMemoButton => '+ 新增備忘';

  @override
  String todayNoMemos(String date) {
    return '$date 尚無備忘錄。點選「+ 新增備忘」隨時記錄。';
  }

  @override
  String get sectionTasksAndReminders => '待辦與提醒';

  @override
  String get addTaskButton => '+ 新增待辦';

  @override
  String get todayClearTitle => '今日尚無安排';

  @override
  String get todayClearSubtitle => '這一天尚未安排行程、日常或任何預約。';

  @override
  String get todayAddToTimeline => '新增至時間軸';

  @override
  String todayNoTasks(String date) {
    return '$date 沒有到期任務。點選「+ 新增待辦」來建立。';
  }

  @override
  String get statEvents => '行程';

  @override
  String get statMemo => '備忘';

  @override
  String get statBookings => '預約';

  @override
  String get statTasks => '待辦';

  @override
  String get calendarMonth => '月檢視';

  @override
  String get calendarAgenda => '近期日程';

  @override
  String get filterAll => '全部';

  @override
  String get filterEvents => '行程';

  @override
  String get filterBookings => '預約';

  @override
  String get filterMemos => '備忘';

  @override
  String get filterTasks => '待辦';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個項目',
    );
    return '$_temp0';
  }

  @override
  String get calendarEmptyTitle => '尚無排程';

  @override
  String get calendarEmptySubtitle => '點選下方按鈕來為這一天安排行程、備忘錄或預約。';

  @override
  String get calendarScheduleAction => '立即排程';

  @override
  String agendaEmptyTitle(String filter) {
    return '近期沒有「$filter」項目';
  }

  @override
  String get agendaEmptySubtitle => '未來 14 天內沒有符合此篩選條件的排程。';

  @override
  String get bookingsAppointments => '預約紀錄';

  @override
  String get bookingsBookSlot => '預約時段';

  @override
  String get bookingsAvailability => '可預約設定';

  @override
  String bookingsUpcomingHeader(int count) {
    return '即將到來（$count）';
  }

  @override
  String bookingsPastHeader(int count) {
    return '歷史紀錄（$count）';
  }

  @override
  String get bookingsBookSlotShort => '+ 新增預約';

  @override
  String get bookingsEmptyTitle => '尚無預約紀錄';

  @override
  String get bookingsEmptySubtitle => '自由輸入看診、餐廳訂位、剪髮或會議等任何預約，系統會自動提供不衝突的空檔。';

  @override
  String get bookingsEmptyAction => '新增預約';

  @override
  String get bookingsNoUpcoming => '目前沒有即將到來的預約，可切換至「預約時段」自行新增。';

  @override
  String get bookingsStepDetails => '1. 預約內容與時長';

  @override
  String get bookingsStepChooseDate => '2. 選擇日期';

  @override
  String bookingsStepSlots(String date) {
    return '3. 可預約時段（$date）';
  }

  @override
  String get bookingsStepOptionalDetails => '4. 補充資訊（選填）';

  @override
  String bookingsSlotsOpen(int count) {
    return '餘 $count 檔';
  }

  @override
  String get bookingsSlotsFull => '已滿';

  @override
  String bookingsNoSlotsOnDate(String date) {
    return '$date 沒有可預約時段。請選擇其他日期，或調整可預約時間與保護時段。';
  }

  @override
  String get placeholderBookingTitle => '預約項目（例如：牙醫、餐廳訂位、剪髮）';

  @override
  String get placeholderBookingWith => '地點或對象（選填）';

  @override
  String get placeholderBookingContact => '電話、Email 或訂位編號（選填）';

  @override
  String get placeholderBookingAgenda => '備註或提醒事項（選填）';

  @override
  String get confirmBookingButton => '確認預約';

  @override
  String bookAtDateTimeButton(String dateTime) {
    return '預約 $dateTime';
  }

  @override
  String get dialogMissingDetails => '資料未完整';

  @override
  String get dialogSelectSlotFirst => '請先選擇一個可預約時段。';

  @override
  String get dialogEnterBookingTitle => '請輸入預約項目名稱以確認預約。';

  @override
  String get dialogBookingConfirmed => '預約已確認';

  @override
  String dialogBookingConfirmedBody(String title, String dateTime) {
    return '已預約「$title」，時間為 $dateTime。';
  }

  @override
  String get actionMarkConfirmed => '標記為已確認';

  @override
  String get actionMarkCompleted => '標記為已完成';

  @override
  String get actionCancelAppointment => '取消預約';

  @override
  String get actionDeleteBooking => '刪除預約';

  @override
  String get availabilityWorkingDays => '可預約星期';

  @override
  String get availabilityWorkingDaysFooter => '已保護的日常時段與個人行程會自動從這些時段中排除，避免衝突。';

  @override
  String get availabilityStartTime => '開始時間';

  @override
  String get availabilityEndTime => '結束時間';

  @override
  String get availabilityStartOfDay => '開始時間';

  @override
  String get availabilityEndOfDay => '結束時間';

  @override
  String get availabilityBuffer => '預約間隔緩衝';

  @override
  String get availabilitySlotInterval => '時段間隔';

  @override
  String get availabilityNoBuffer => '無緩衝';

  @override
  String minutesShort(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String minutesLong(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String get routinesWeeklyBlocks => '每週時數';

  @override
  String get routinesActive => '啟用中';

  @override
  String get routinesShielded => '已保護';

  @override
  String get routinesSectionHeader => '固定時間區塊與日常';

  @override
  String get routinesEmptyTitle => '保護您的黃金時段';

  @override
  String get routinesEmptySubtitle => '建立固定的工作時段與每日習慣，系統會自動顯示於「今天」並防止與預約衝突。';

  @override
  String get routinesCreateButton => '建立時間區塊';

  @override
  String get routinesShieldsBookings => '防止預約衝突';

  @override
  String get routinesCheckOff => '打卡';

  @override
  String get routinesDone => '已完成';

  @override
  String get routineNewTitle => '新增固定時段';

  @override
  String get routineEditTitle => '編輯日常';

  @override
  String get routineDetailsHeader => '基本資訊';

  @override
  String get placeholderRoutineTitle => '名稱（例如：深度工作、晨間散步）';

  @override
  String get routineScheduleHeader => '時間與長度';

  @override
  String get routineStartsAt => '開始時間';

  @override
  String get routineProtectionHeader => '預約保護與代表色';

  @override
  String get routineProtectTitle => '防止與預約重疊';

  @override
  String get routineProtectSubtitle => '避免開放的預約時段與此區塊重疊';

  @override
  String get routineNotesHeader => '備註';

  @override
  String get placeholderRoutineNotes => '執行清單或備忘目標…';

  @override
  String get routineDeleteButton => '刪除日常';

  @override
  String get categoryMemo => '備忘';

  @override
  String get categoryRoutine => '日常';

  @override
  String get categoryWellness => '身心';

  @override
  String get categoryAdmin => '行政';

  @override
  String get entryNewTitle => '新增排程';

  @override
  String entryEditTitle(String kind) {
    return '編輯$kind';
  }

  @override
  String get placeholderEventTitle => '行程標題';

  @override
  String get placeholderMemoTitle => '備忘標題';

  @override
  String get placeholderMemoBody => '輸入備忘內容、筆記或靈感…';

  @override
  String get entryPinToTime => '指定時間顯示於時間軸';

  @override
  String get placeholderTaskTitle => '待辦事項標題';

  @override
  String get placeholderLocation => '地點或視訊連結';

  @override
  String get entryScheduleHeader => '排程時間';

  @override
  String get entryAllDay => '全天';

  @override
  String get entryStarts => '開始';

  @override
  String get entryEnds => '結束';

  @override
  String get entryRepeat => '重複';

  @override
  String get entryAlert => '提醒';

  @override
  String get entryReminderAlert => '提醒時間';

  @override
  String get entryProtectionHeader => '預約保護與顏色';

  @override
  String get entryBlockBookings => '阻擋重疊預約';

  @override
  String get entryBlockBookingsSubtitle => '自動從可預約空檔中隱藏此時段';

  @override
  String get entryNotesPlaceholder => '新增詳細內容、待辦清單或會議議程…';

  @override
  String get entryBookingDetailsHeader => '預約資訊';

  @override
  String get entryBookingTimeHeader => '預約時間';

  @override
  String get entryBookingColorHeader => '代表色';

  @override
  String get errorEnterTitle => '請輸入標題。';

  @override
  String conflictOverlapWarning(String title, String timeRange) {
    return '與「$title」時間重疊（$timeRange）';
  }

  @override
  String get detailProtectedLabel => '已保護 — 自動排除重疊的預約空檔';

  @override
  String get detailMarkNotDone => '標記為未完成';

  @override
  String get detailComplete => '完成';

  @override
  String get detailCancelSlot => '取消時段';

  @override
  String detailDeleteTitle(String kind) {
    return '刪除$kind？';
  }

  @override
  String detailDeleteMessage(String title) {
    return '「$title」將從本機排程中移除。';
  }

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsAppearanceHeader => '外觀主題';

  @override
  String get settingsLanguageHeader => '語言';

  @override
  String get settingsDefaultsHeader => '排程預設';

  @override
  String get settingsDefaultAlert => '預設提醒';

  @override
  String get settingsDefaultAlertTitle => '預設提醒時間';

  @override
  String get settingsBookingHours => '可預約時間';

  @override
  String settingsDaysPerWeek(int days) {
    return '每週 $days 天';
  }

  @override
  String settingsHoursBuffer(String hours, int buffer) {
    return '$hours · 間隔 $buffer 分鐘';
  }

  @override
  String get settingsStorageHeader => '本機儲存';

  @override
  String get settingsStorageFooter => '所有行程、預約與日常皆安全儲存在本機裝置中，離線也能即時存取。';

  @override
  String get settingsOfflineMode => '離線優先模式';

  @override
  String get settingsReloadSample => '重新載入範例排程';

  @override
  String get settingsClearAll => '清除所有排程資料';

  @override
  String get dialogLoadSampleTitle => '重新載入範例排程？';

  @override
  String get dialogLoadSampleBody => '這將以 Hazel 的示範排程取代您目前的本機行程、預約與日常。';

  @override
  String get dialogLoadSampleAction => '載入範例';

  @override
  String get dialogClearAllTitle => '清除所有排程資料？';

  @override
  String get dialogClearAllBody => '將移除所有本機行程、待辦、預約與日常，但會保留您的可預約時間設定。';

  @override
  String get dialogClearAllAction => '全部清除';

  @override
  String get subtitleBooking => '預約';

  @override
  String get subtitleRecurringRoutine => '固定日常';

  @override
  String get clearDayButton => '清空當天';

  @override
  String get clearWeekButton => '清空當週';

  @override
  String get restoreButton => '回復';

  @override
  String clearedDayBanner(String date) {
    return '已清空 $date 排程';
  }

  @override
  String clearedWeekBanner(String date) {
    return '已清空當週排程（$date起）';
  }

  @override
  String get clearedAllBanner => '已清空全部排程';

  @override
  String get settingsRestoreCleared => '回復上次清空的排程';

  @override
  String get routineFrequencyWeekly => '每週';

  @override
  String get routineFrequencyMonthly => '每月';

  @override
  String get routineMonthlyPrefix => '每月';

  @override
  String routineMonthlySelected(String days) {
    return '已選日期：每月 $days 日';
  }

  @override
  String get todayTimedTasksNote => '有指定時間的待辦已顯示於上方時間軸；點選「+ 新增待辦」可加入不限時待辦。';

  @override
  String get calendarsTitle => '日曆分類';

  @override
  String get calendarsManageButton => '管理';

  @override
  String get calendarsShowAll => '全部顯示';

  @override
  String get calendarsShowOnly => '只看';

  @override
  String calendarsVisibleSummary(int visible, int total) {
    return '顯示 $visible/$total 個日曆';
  }

  @override
  String get calendarsListHeader => '我的日曆';

  @override
  String get calendarsListFooter =>
      '自由勾選想顯示的 1–2 個或多個日曆，未勾選的項目會自動隱藏；長按篩選膠囊可一鍵只看該日曆。';

  @override
  String get calendarsNewTitle => '新增日曆';

  @override
  String get calendarsEditTitle => '編輯日曆';

  @override
  String get calendarsAddButton => '+ 新增日曆';

  @override
  String get calendarsNamePlaceholder => '日曆名稱（例如：進修、副業、旅遊）';

  @override
  String get calendarsDeleteButton => '刪除日曆';

  @override
  String get calendarsDeleteConfirmTitle => '確定刪除日曆？';

  @override
  String calendarsDeleteConfirmBody(String name) {
    return '「$name」內的排程項目將自動移至其他日曆保留，不會遺失。';
  }

  @override
  String get entryCalendarLabel => '所屬日曆';

  @override
  String get settingsCalendarsTitle => '日曆分類';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => 'Hazel';

  @override
  String get tabToday => '今天';

  @override
  String get tabCalendar => '行事曆';

  @override
  String get tabBookings => '預約';

  @override
  String get tabRoutines => '日常';

  @override
  String get actionCancel => '取消';

  @override
  String get actionDone => '完成';

  @override
  String get actionSave => '儲存';

  @override
  String get actionAdd => '新增';

  @override
  String get actionEdit => '編輯';

  @override
  String get actionDelete => '刪除';

  @override
  String get actionClose => '關閉';

  @override
  String get actionOk => '確定';

  @override
  String get actionSelect => '選擇';

  @override
  String get labelToday => '今天';

  @override
  String get labelTomorrow => '明天';

  @override
  String get labelAllDay => '全天';

  @override
  String get kindEvent => '行程';

  @override
  String get kindMemo => '備忘';

  @override
  String get kindRoutine => '日常';

  @override
  String get kindBooking => '預約';

  @override
  String get kindTask => '待辦';

  @override
  String get badgeProtected => '已保護';

  @override
  String get recurrenceNone => '不重複';

  @override
  String get recurrenceDaily => '每天';

  @override
  String get recurrenceWeekdays => '平日（週一至週五）';

  @override
  String get recurrenceWeekly => '每週';

  @override
  String get recurrenceMonthly => '每月';

  @override
  String get reminderNone => '無';

  @override
  String get reminderAtTime => '開始時提醒';

  @override
  String get reminderFiveMin => '5 分鐘前';

  @override
  String get reminderFifteenMin => '15 分鐘前';

  @override
  String get reminderThirtyMin => '30 分鐘前';

  @override
  String get reminderOneHour => '1 小時前';

  @override
  String get statusConfirmed => '已確認';

  @override
  String get statusPending => '待確認';

  @override
  String get statusCompleted => '已完成';

  @override
  String get statusCancelled => '已取消';

  @override
  String get themeSystem => '跟隨系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get languageSystem => '跟隨系統';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String get sectionTimeline => '時間軸';

  @override
  String get sectionMemos => '備忘錄';

  @override
  String get addMemoButton => '+ 新增備忘';

  @override
  String todayNoMemos(String date) {
    return '$date 尚無備忘錄。點選「+ 新增備忘」隨時記錄。';
  }

  @override
  String get sectionTasksAndReminders => '待辦與提醒';

  @override
  String get addTaskButton => '+ 新增待辦';

  @override
  String get todayClearTitle => '今日尚無安排';

  @override
  String get todayClearSubtitle => '這一天尚未安排行程、日常或任何預約。';

  @override
  String get todayAddToTimeline => '新增至時間軸';

  @override
  String todayNoTasks(String date) {
    return '$date 沒有到期任務。點選「+ 新增待辦」來建立。';
  }

  @override
  String get statEvents => '行程';

  @override
  String get statMemo => '備忘';

  @override
  String get statBookings => '預約';

  @override
  String get statTasks => '待辦';

  @override
  String get calendarMonth => '月檢視';

  @override
  String get calendarAgenda => '近期日程';

  @override
  String get filterAll => '全部';

  @override
  String get filterEvents => '行程';

  @override
  String get filterBookings => '預約';

  @override
  String get filterMemos => '備忘';

  @override
  String get filterTasks => '待辦';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個項目',
    );
    return '$_temp0';
  }

  @override
  String get calendarEmptyTitle => '尚無排程';

  @override
  String get calendarEmptySubtitle => '點選下方按鈕來為這一天安排行程、備忘錄或預約。';

  @override
  String get calendarScheduleAction => '立即排程';

  @override
  String agendaEmptyTitle(String filter) {
    return '近期沒有「$filter」項目';
  }

  @override
  String get agendaEmptySubtitle => '未來 14 天內沒有符合此篩選條件的排程。';

  @override
  String get bookingsAppointments => '預約紀錄';

  @override
  String get bookingsBookSlot => '預約時段';

  @override
  String get bookingsAvailability => '可預約設定';

  @override
  String bookingsUpcomingHeader(int count) {
    return '即將到來（$count）';
  }

  @override
  String bookingsPastHeader(int count) {
    return '歷史紀錄（$count）';
  }

  @override
  String get bookingsBookSlotShort => '+ 新增預約';

  @override
  String get bookingsEmptyTitle => '尚無預約紀錄';

  @override
  String get bookingsEmptySubtitle => '自由輸入看診、餐廳訂位、剪髮或會議等任何預約，系統會自動提供不衝突的空檔。';

  @override
  String get bookingsEmptyAction => '新增預約';

  @override
  String get bookingsNoUpcoming => '目前沒有即將到來的預約，可切換至「預約時段」自行新增。';

  @override
  String get bookingsStepDetails => '1. 預約內容與時長';

  @override
  String get bookingsStepChooseDate => '2. 選擇日期';

  @override
  String bookingsStepSlots(String date) {
    return '3. 可預約時段（$date）';
  }

  @override
  String get bookingsStepOptionalDetails => '4. 補充資訊（選填）';

  @override
  String bookingsSlotsOpen(int count) {
    return '餘 $count 檔';
  }

  @override
  String get bookingsSlotsFull => '已滿';

  @override
  String bookingsNoSlotsOnDate(String date) {
    return '$date 沒有可預約時段。請選擇其他日期，或調整可預約時間與保護時段。';
  }

  @override
  String get placeholderBookingTitle => '預約項目（例如：牙醫、餐廳訂位、剪髮）';

  @override
  String get placeholderBookingWith => '地點或對象（選填）';

  @override
  String get placeholderBookingContact => '電話、Email 或訂位編號（選填）';

  @override
  String get placeholderBookingAgenda => '備註或提醒事項（選填）';

  @override
  String get confirmBookingButton => '確認預約';

  @override
  String bookAtDateTimeButton(String dateTime) {
    return '預約 $dateTime';
  }

  @override
  String get dialogMissingDetails => '資料未完整';

  @override
  String get dialogSelectSlotFirst => '請先選擇一個可預約時段。';

  @override
  String get dialogEnterBookingTitle => '請輸入預約項目名稱以確認預約。';

  @override
  String get dialogBookingConfirmed => '預約已確認';

  @override
  String dialogBookingConfirmedBody(String title, String dateTime) {
    return '已預約「$title」，時間為 $dateTime。';
  }

  @override
  String get actionMarkConfirmed => '標記為已確認';

  @override
  String get actionMarkCompleted => '標記為已完成';

  @override
  String get actionCancelAppointment => '取消預約';

  @override
  String get actionDeleteBooking => '刪除預約';

  @override
  String get availabilityWorkingDays => '可預約星期';

  @override
  String get availabilityWorkingDaysFooter => '已保護的日常時段與個人行程會自動從這些時段中排除，避免衝突。';

  @override
  String get availabilityStartTime => '開始時間';

  @override
  String get availabilityEndTime => '結束時間';

  @override
  String get availabilityStartOfDay => '開始時間';

  @override
  String get availabilityEndOfDay => '結束時間';

  @override
  String get availabilityBuffer => '預約間隔緩衝';

  @override
  String get availabilitySlotInterval => '時段間隔';

  @override
  String get availabilityNoBuffer => '無緩衝';

  @override
  String minutesShort(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String minutesLong(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String get routinesWeeklyBlocks => '每週時數';

  @override
  String get routinesActive => '啟用中';

  @override
  String get routinesShielded => '已保護';

  @override
  String get routinesSectionHeader => '固定時間區塊與日常';

  @override
  String get routinesEmptyTitle => '保護您的黃金時段';

  @override
  String get routinesEmptySubtitle => '建立固定的工作時段與每日習慣，系統會自動顯示於「今天」並防止與預約衝突。';

  @override
  String get routinesCreateButton => '建立時間區塊';

  @override
  String get routinesShieldsBookings => '防止預約衝突';

  @override
  String get routinesCheckOff => '打卡';

  @override
  String get routinesDone => '已完成';

  @override
  String get routineNewTitle => '新增固定時段';

  @override
  String get routineEditTitle => '編輯日常';

  @override
  String get routineDetailsHeader => '基本資訊';

  @override
  String get placeholderRoutineTitle => '名稱（例如：深度工作、晨間散步）';

  @override
  String get routineScheduleHeader => '時間與長度';

  @override
  String get routineStartsAt => '開始時間';

  @override
  String get routineProtectionHeader => '預約保護與代表色';

  @override
  String get routineProtectTitle => '防止與預約重疊';

  @override
  String get routineProtectSubtitle => '避免開放的預約時段與此區塊重疊';

  @override
  String get routineNotesHeader => '備註';

  @override
  String get placeholderRoutineNotes => '執行清單或備忘目標…';

  @override
  String get routineDeleteButton => '刪除日常';

  @override
  String get categoryMemo => '備忘';

  @override
  String get categoryRoutine => '日常';

  @override
  String get categoryWellness => '身心';

  @override
  String get categoryAdmin => '行政';

  @override
  String get entryNewTitle => '新增排程';

  @override
  String entryEditTitle(String kind) {
    return '編輯$kind';
  }

  @override
  String get placeholderEventTitle => '行程標題';

  @override
  String get placeholderMemoTitle => '備忘標題';

  @override
  String get placeholderMemoBody => '輸入備忘內容、筆記或靈感…';

  @override
  String get entryPinToTime => '指定時間顯示於時間軸';

  @override
  String get placeholderTaskTitle => '待辦事項標題';

  @override
  String get placeholderLocation => '地點或視訊連結';

  @override
  String get entryScheduleHeader => '排程時間';

  @override
  String get entryAllDay => '全天';

  @override
  String get entryStarts => '開始';

  @override
  String get entryEnds => '結束';

  @override
  String get entryRepeat => '重複';

  @override
  String get entryAlert => '提醒';

  @override
  String get entryReminderAlert => '提醒時間';

  @override
  String get entryProtectionHeader => '預約保護與顏色';

  @override
  String get entryBlockBookings => '阻擋重疊預約';

  @override
  String get entryBlockBookingsSubtitle => '自動從可預約空檔中隱藏此時段';

  @override
  String get entryNotesPlaceholder => '新增詳細內容、待辦清單或會議議程…';

  @override
  String get entryBookingDetailsHeader => '預約資訊';

  @override
  String get entryBookingTimeHeader => '預約時間';

  @override
  String get entryBookingColorHeader => '代表色';

  @override
  String get errorEnterTitle => '請輸入標題。';

  @override
  String conflictOverlapWarning(String title, String timeRange) {
    return '與「$title」時間重疊（$timeRange）';
  }

  @override
  String get detailProtectedLabel => '已保護 — 自動排除重疊的預約空檔';

  @override
  String get detailMarkNotDone => '標記為未完成';

  @override
  String get detailComplete => '完成';

  @override
  String get detailCancelSlot => '取消時段';

  @override
  String detailDeleteTitle(String kind) {
    return '刪除$kind？';
  }

  @override
  String detailDeleteMessage(String title) {
    return '「$title」將從本機排程中移除。';
  }

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsAppearanceHeader => '外觀主題';

  @override
  String get settingsLanguageHeader => '語言';

  @override
  String get settingsDefaultsHeader => '排程預設';

  @override
  String get settingsDefaultAlert => '預設提醒';

  @override
  String get settingsDefaultAlertTitle => '預設提醒時間';

  @override
  String get settingsBookingHours => '可預約時間';

  @override
  String settingsDaysPerWeek(int days) {
    return '每週 $days 天';
  }

  @override
  String settingsHoursBuffer(String hours, int buffer) {
    return '$hours · 間隔 $buffer 分鐘';
  }

  @override
  String get settingsStorageHeader => '本機儲存';

  @override
  String get settingsStorageFooter => '所有行程、預約與日常皆安全儲存在本機裝置中，離線也能即時存取。';

  @override
  String get settingsOfflineMode => '離線優先模式';

  @override
  String get settingsReloadSample => '重新載入範例排程';

  @override
  String get settingsClearAll => '清除所有排程資料';

  @override
  String get dialogLoadSampleTitle => '重新載入範例排程？';

  @override
  String get dialogLoadSampleBody => '這將以 Hazel 的示範排程取代您目前的本機行程、預約與日常。';

  @override
  String get dialogLoadSampleAction => '載入範例';

  @override
  String get dialogClearAllTitle => '清除所有排程資料？';

  @override
  String get dialogClearAllBody => '將移除所有本機行程、待辦、預約與日常，但會保留您的可預約時間設定。';

  @override
  String get dialogClearAllAction => '全部清除';

  @override
  String get subtitleBooking => '預約';

  @override
  String get subtitleRecurringRoutine => '固定日常';

  @override
  String get clearDayButton => '清空當天';

  @override
  String get clearWeekButton => '清空當週';

  @override
  String get restoreButton => '回復';

  @override
  String clearedDayBanner(String date) {
    return '已清空 $date 排程';
  }

  @override
  String clearedWeekBanner(String date) {
    return '已清空當週排程（$date起）';
  }

  @override
  String get clearedAllBanner => '已清空全部排程';

  @override
  String get settingsRestoreCleared => '回復上次清空的排程';

  @override
  String get routineFrequencyWeekly => '每週';

  @override
  String get routineFrequencyMonthly => '每月';

  @override
  String get routineMonthlyPrefix => '每月';

  @override
  String routineMonthlySelected(String days) {
    return '已選日期：每月 $days 日';
  }

  @override
  String get todayTimedTasksNote => '有指定時間的待辦已顯示於上方時間軸；點選「+ 新增待辦」可加入不限時待辦。';

  @override
  String get calendarsTitle => '日曆分類';

  @override
  String get calendarsManageButton => '管理';

  @override
  String get calendarsShowAll => '全部顯示';

  @override
  String get calendarsShowOnly => '只看';

  @override
  String calendarsVisibleSummary(int visible, int total) {
    return '顯示 $visible/$total 個日曆';
  }

  @override
  String get calendarsListHeader => '我的日曆';

  @override
  String get calendarsListFooter =>
      '自由勾選想顯示的 1–2 個或多個日曆，未勾選的項目會自動隱藏；長按篩選膠囊可一鍵只看該日曆。';

  @override
  String get calendarsNewTitle => '新增日曆';

  @override
  String get calendarsEditTitle => '編輯日曆';

  @override
  String get calendarsAddButton => '+ 新增日曆';

  @override
  String get calendarsNamePlaceholder => '日曆名稱（例如：進修、副業、旅遊）';

  @override
  String get calendarsDeleteButton => '刪除日曆';

  @override
  String get calendarsDeleteConfirmTitle => '確定刪除日曆？';

  @override
  String calendarsDeleteConfirmBody(String name) {
    return '「$name」內的排程項目將自動移至其他日曆保留，不會遺失。';
  }

  @override
  String get entryCalendarLabel => '所屬日曆';

  @override
  String get settingsCalendarsTitle => '日曆分類';
}
