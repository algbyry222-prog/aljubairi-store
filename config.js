// =========================================================================
// إعدادات الربط السحابي لموقع الجبيري لتجارة الأدوات المنزلية (Supabase)
// ملاحظة أمنية: مفتاح anon هو مفتاح عام آمن للواجهة لأن الحماية تتم عبر
// سياسات Row Level Security (RLS) وحساب المدير داخل Supabase.
// لا تضع هنا أبداً كلمة مرور المدير أو مفتاح service_role السري.
// =========================================================================

window.ALJUBAIRI_CONFIG = {
  // الصق رابط مشروعك من Supabase (مثال: https://xxxxxxxxxxxx.supabase.co)
  SUPABASE_URL: "https://ojhspxnflebmztcwrtxb.supabase.co",

  // الصق مفتاح anon public من إعدادات API في Supabase
  SUPABASE_ANON_KEY: "sb_publishable_VopFD5TzNx9iExW_nGFC6Q_fd0y-Rss",

  // اسم مجلد تخزين الصور في Supabase Storage (لا تغيّره إلا إذا غيّرته في SQL)
  STORAGE_BUCKET: "media"
};
