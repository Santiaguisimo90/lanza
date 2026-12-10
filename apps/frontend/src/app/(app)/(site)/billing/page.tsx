export const dynamic = 'force-dynamic';
import { BillingComponent } from '@gitroom/frontend/components/billing/billing.component';
import { PlanComponent } from '@gitroom/frontend/components/billing/plan.component';
import { Metadata } from 'next';
import { isGeneralServerSide } from '@gitroom/helpers/utils/is.general.server.side';
export const metadata: Metadata = {
  title: `${isGeneralServerSide() ? 'Lanza' : 'Gitroom'} Billing`,
  description: '',
};
export default async function Page() {
  return (
    <div className="bg-newBgColorInner flex-1 flex-col flex p-[20px] gap-[12px]">
      {process.env.MANUAL_BILLING === 'true' ? (
        <PlanComponent />
      ) : (
        <BillingComponent />
      )}
    </div>
  );
}
