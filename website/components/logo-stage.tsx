import Image from "next/image";

type LogoStageProps = {
  tone?: "dark" | "light";
};

export function LogoStage({ tone = "dark" }: LogoStageProps) {
  return (
    <div className={`logo-stage logo-stage--${tone}`}>
      <div className="logo-stage__halo" />
      <div className="logo-stage__frame">
        <Image
          src="/zap-logo.png"
          alt="Zap logo"
          width={880}
          height={880}
          priority
          className="logo-stage__image"
        />
      </div>
      <div className="logo-stage__caption">
        <span>Zap identity</span>
        <strong>Midnight field, cyan signal, amber strike.</strong>
      </div>
    </div>
  );
}
