# heavy-job-runner

重活调度仓库：GitHub Actions 手动触发，在官方 runner（4 vCPU / 16 GB）上跑正经批处理/基准，结果打包成 artifact 取回。
只跑构建/转码/推理/批处理，绝不跑代理/挖矿。

触发：`gh workflow run heavy-job.yml -R museuser15416081/heavy-job-runner -f job_command="..."`

