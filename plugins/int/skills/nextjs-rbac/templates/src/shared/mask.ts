// ปิดบังอีเมลฝั่ง server ก่อนส่งให้หน้าจอ (data-protection.md) client ได้แค่ค่าที่ปิดแล้ว
export function maskEmail(email: string) {
  const [user, domain] = email.split("@");
  return domain ? `${user.slice(0, 1)}***@${domain}` : "***";
}
