import { useEffect, useState } from 'react';
import { registerPlugin, Capacitor } from '@capacitor/core';
import { уНатива } from './уНатива';

/* СРОК ПОДПИСИ iOS-СБОРКИ — ДОРОГА К НАТИВУ.

   Дату читает нативная сторона из профиля, вшитого в сборку (ios/App/App/Подпись.swift): веб до
   `embedded.mobileprovision` не достанет. Здесь только вызов и разбор ответа.

   В БРАУЗЕРЕ И НА ANDROID ЭТОГО НЕТ, и это не упущение: у страницы и у APK нет срока, после
   которого их надо переподписывать, — молчим, а не показываем «неизвестно». */

interface Плагин {
  /** ISO-8601 момента окончания подписи; пустой ответ — профиля нет или он не прочитался. */
  подпись(): Promise<{ до?: string }>;
}
const Native = registerPlugin<Плагин>('SugarLifeBridge');

export const подписьВозможна = (): boolean =>
  Capacitor.isNativePlatform() && Capacitor.getPlatform() === 'ios';

/** Момент окончания подписи, мс. null — платформа не та, сборка старше метода или профиль не прочитался. */
export async function срокПодписи(): Promise<number | null> {
  if (!подписьВозможна()) return null;
  return уНатива('подпись', async () => {
    const ответ = await Native.подпись();
    const мс = Date.parse(ответ.до ?? '');
    return Number.isFinite(мс) ? мс : null;
  }, null);
}

/** Срок подписи для экрана. Читаем один раз: за время жизни окна эта дата не меняется. */
export function useСрокПодписи(): number | null {
  const [до, setДо] = useState<number | null>(null);
  useEffect(() => { void срокПодписи().then(setДо); }, []);
  return до;
}
