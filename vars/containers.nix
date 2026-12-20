_: {
  nezha-server = {
    image = "registry.cn-shanghai.aliyuncs.com/naibahq/nezha-dashboard";
    digest = "sha256:bd2c500f0481644c70690d6cb1a12fad425025bb5370c98af42e724a6fea10b5";
  };
  immich-machine-learning = {
    image = "m.daocloud.io/ghcr.io/immich-app/immich-machine-learning";
    latestTag = "release";
    digest = "sha256:bf48002b2d1a0e0a63fd4c9d9f43e554fc92c3f488bcf11952f3efe33fb5ca87";
  };
  siyuan-server = {
    image = "m.daocloud.io/docker.io/b3log/siyuan";
    digest = "sha256:2fec11cb76d476a25cec446e5267e0bb39de5fef43a87c893d35ed5fa8ab0589";
  };
  cloudreve = {
    image = "m.daocloud.io/docker.io/cloudreve/cloudreve";
    digest = "sha256:a71c51548f8c6795cd4d9a7a069768a3ffccf7494003bd05594f683a25232deb";
  };
  cloudreve-redis = {
    image = "m.daocloud.io/docker.io/library/redis";
    digest = "sha256:f0f308ce3b9a22a57e11df9e8d7fdfc48daf4351c3ca3d2c017a2fb0e9df071a";
  };
  cloudreve-postgresql = {
    image = "m.daocloud.io/docker.io/library/postgres";
    digest = "sha256:f8f9045d6c44914ba11f543c384de341695e210d2af440c6b82a409de20a80c6";
  };
  xpipe-webtop = {
    image = "gh.qninq.cn/ghcr.io/xpipe-io/xpipe-webtop";
    digest = "sha256:425cca447a077d19c688538d05ee03a396b2b5da741ab311be9107116099ea12";
  };
  ncm-api = {
    image = "gh.qninq.cn/moefurina/ncm-api";
    digest = "sha256:fbc6d8754df97af30d8d2747fc377bb732578e7e107d4700ee2bb0a299ad6cae";
  };
  sub2api = {
    image = "gh.qninq.cn/ghcr.io/wei-shaw/sub2api";
    digest = "sha256:30bd0f830d902f7474563c6b20cf610f2bd36a517a6ab33dba58dd248b070ddf";
  };
  sub2api-postgres = {
    image = "m.daocloud.io/docker.io/library/postgres";
    latestTag = "18-alpine";
    digest = "sha256:8b91ad9fee480dd9c050dd82285299bd6922db2a7cf19afb00fdb936ec561ce5";
  };
  sub2api-redis = {
    image = "m.daocloud.io/docker.io/library/redis";
    latestTag = "8-alpine";
    digest = "sha256:7c001f908c1ff6b7cb87fabf75dce17abea4de0f4a4a1e26d94a43a7c2a4ddb2";
  };
}
