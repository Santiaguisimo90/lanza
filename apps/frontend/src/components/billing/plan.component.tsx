'use client';

import { FC } from 'react';
import { useUser } from '@gitroom/frontend/components/layout/user.context';

const PLANES = [
  {
    clave: 'STANDARD',
    nombre: 'Estándar',
    precio: 29,
    anual: 278,
    puntos: ['5 canales', '1 usuario', 'Publicaciones ilimitadas'],
  },
  {
    clave: 'PRO',
    nombre: 'Pro',
    precio: 49,
    anual: 470,
    puntos: [
      '30 canales',
      'Usuarios ilimitados',
      'Publicaciones ilimitadas',
    ],
  },
];

const CUENTAS = [
  { banco: 'Banco Pichincha', cuenta: '2100321749' },
  { banco: 'Banco del Pacífico', cuenta: '8400784' },
  { banco: 'Banco Rumiñahui', cuenta: '8032483604' },
];

const fecha =(ms?: number | null) =>
  ms
    ? new Date(ms).toLocaleDateString('es-EC', {
        day: 'numeric',
        month: 'long',
        year: 'numeric',
      })
    : '';

export const PlanComponent: FC = () => {
  const user = useUser();
  const actual = user?.tier?.current;
  let estado = '';
  if (actual === 'TRIAL') {
    estado = user?.planExpired
      ? `Tu prueba gratis terminó el ${fecha(user?.trialEndsAt)}.`
      : `Estás en la prueba gratis, hasta el ${fecha(user?.trialEndsAt)}.`;
  } else if (user?.planExpired) {
    estado = `Tu plan venció el ${fecha(user?.paidUntil)}.`;
  } else if (user?.paidUntil) {
    estado = `Plan activo hasta el ${fecha(user?.paidUntil)}.`;
  } else {
    estado = 'Plan activo.';
  }

  return (
    <div className="flex flex-col gap-[24px] max-w-[760px]">
      <div>
        <h1 className="text-[28px] font-[500]">Tu plan</h1>
        <p className="mt-[8px] text-[16px]">{estado}</p>
        {actual === 'TRIAL' && (
          <p className="mt-[4px] text-[14px] opacity-70">
            La prueba incluye hasta 2 canales y 30 publicaciones.
          </p>
        )}
      </div>
      <div className="grid grid-cols-1 sm:grid-cols-2 gap-[16px]">
        {PLANES.map((p) => (
          <div
            key={p.clave}
            className={`rounded-[12px] border p-[20px] flex flex-col gap-[8px] ${
              actual === p.clave ? 'border-[#C8A45E]' : 'border-fifth'
            }`}
          >
            <div className="text-[18px] font-[500]">{p.nombre}</div>
            <div className="text-[32px] font-[600]">
              ${p.precio}
              <span className="text-[14px] font-[400] opacity-70"> al mes</span>
            </div>
            <div className="text-[13px] opacity-70">
              o ${p.anual} pagando el año
            </div>
            <ul className="mt-[8px] text-[14px] list-disc ps-[18px]">
              {p.puntos.map((x) => (
                <li key={x}>{x}</li>
              ))}
            </ul>
            {actual === p.clave && (
              <div className="mt-[8px] text-[13px] text-[#C8A45E]">
                Tu plan actual
              </div>
            )}
          </div>
        ))}
      </div>
      <div className="rounded-[12px] border border-fifth p-[20px] text-[14px] flex flex-col gap-[6px]">
        <div className="text-[16px] font-[500]">Cómo activar o renovar</div>
        <div>
          1. Haz una transferencia a cualquiera de estas cuentas (corrientes, a
          nombre de CONS-INMOBILIARIO-EC S.A.S., RUC 2390638968001):
        </div>
        <ul className="list-disc ps-[18px]">
          {CUENTAS.map((c) => (
            <li key={c.banco}>
              <b>{c.banco}</b>: cuenta corriente {c.cuenta}
            </li>
          ))}
        </ul>
        <div>
          2. Envía el comprobante a{' '}
          <a
            className="underline"
            href="mailto:facturacion@inmobiliarioec.com?subject=Plan%20de%20Lanza"
          >
            facturacion@inmobiliarioec.com
          </a>{' '}
          con el correo de tu cuenta y el plan que elegiste. Activamos tu plan
          apenas verifiquemos el pago.
        </div>
        <div className="opacity-70">Precios en dólares, sin impuestos.</div>
      </div>
    </div>
  );
};
