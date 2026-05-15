{ pkgs, ... }: {
  channel = "stable-24.05";

  packages = [
    pkgs.nodejs_20
    pkgs.nodePackages.pnpm
  ];

  services.postgres = {
    enable = true;
    enableTcp = true;
  };

  services.redis = {
    enable = true;
  };

  env = {
    DATABASE_URL = "postgresql://user:@localhost:5432/abugida";
    REDIS_URL = "redis://localhost:6379";
    NEXTAUTH_URL = "https://$WEB_HOST";
    NODE_ENV = "development";
  };

  idx = {
    extensions = [
      "Prisma.prisma"
      "bradlc.vscode-tailwindcss"
      "esbenp.prettier-vscode"
      "dbaeumer.vscode-eslint"
    ];

    previews = {
      enable = true;
      previews = {
        web = {
          command = ["pnpm" "dev" "--port" "$PORT" "--hostname" "0.0.0.0"];
          manager = "web";
        };
      };
    };

    workspace = {
      onCreate = {
        install = "pnpm install";
        setup-db = ''
          psql -c "CREATE DATABASE abugida;" || true
          psql -c "CREATE USER abugida_user WITH PASSWORD 'changeme';" || true
          psql -c "GRANT ALL PRIVILEGES ON DATABASE abugida TO abugida_user;" || true
          pnpm prisma migrate dev --name init
          pnpm prisma db seed
        '';
      };
      onStart = {
        dev = "pnpm dev";
      };
    };
  };
}