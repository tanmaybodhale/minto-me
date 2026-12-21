const MSG91_OTP_URL = 'https://control.msg91.com/api/v5/otp';

interface Msg91Response {
  type: 'success' | 'error';
  message: string;
}

function getConfig(): { authKey: string; templateId: string } {
  const authKey = process.env.MSG91_AUTH_KEY;
  const templateId = process.env.MSG91_TEMPLATE_ID;
  if (!authKey || !templateId) {
    throw new Error('MSG91_AUTH_KEY or MSG91_TEMPLATE_ID is not set');
  }
  return { authKey, templateId };
}

// MSG91 expects the number with country code, e.g. 91XXXXXXXXXX
function toMsg91Mobile(phone: string): string {
  return `91${phone}`;
}

export async function sendOtp(phone: string): Promise<Msg91Response> {
  const { authKey, templateId } = getConfig();
  const url = `${MSG91_OTP_URL}?template_id=${templateId}&mobile=${toMsg91Mobile(phone)}`;
  const response = await fetch(url, {
    method: 'POST',
    headers: { authkey: authKey, 'Content-Type': 'application/json' },
  });
  return (await response.json()) as Msg91Response;
}

export async function verifyOtp(phone: string, otp: string): Promise<Msg91Response> {
  const { authKey } = getConfig();
  const url = `${MSG91_OTP_URL}/verify?otp=${otp}&mobile=${toMsg91Mobile(phone)}`;
  const response = await fetch(url, {
    method: 'POST',
    headers: { authkey: authKey },
  });
  return (await response.json()) as Msg91Response;
}

export async function resendOtp(phone: string, retryType: 'text' | 'voice' = 'text'): Promise<Msg91Response> {
  const { authKey } = getConfig();
  const url = `${MSG91_OTP_URL}/retry?mobile=${toMsg91Mobile(phone)}&retrytype=${retryType}`;
  const response = await fetch(url, {
    method: 'POST',
    headers: { authkey: authKey },
  });
  return (await response.json()) as Msg91Response;
}
