//
//  NewFeaturesView.swift
//  AltStore
//
//  底部栏新增页：中文界面，旧的页面不动。
//

import SwiftUI

struct NewFeaturesView: View
{
    @State private var isSignedIn: Bool = false
    @State private var accountName: String = "未登录"
    @State private var tunnelOn: Bool = false
    @State private var pairingReady: Bool = false
    @State private var logText: String = "等待操作…"

    private var loginButtonTitle: String { isSignedIn ? "退出登录" : "一键登录" }

    var body: some View
    {
        NavigationView
        {
            List
            {
                Section(header: Text("账号"))
                {
                    HStack
                    {
                        Text("状态")
                        Spacer()
                        Text(isSignedIn ? "已登录" : "未登录")
                            .foregroundColor(isSignedIn ? .green : .secondary)
                    }

                    if isSignedIn
                    {
                        HStack
                        {
                            Text("Apple ID")
                            Spacer()
                            Text(accountName).foregroundColor(.secondary)
                        }
                    }

                    Button(action: {
                        // TODO: 换成自己的登录逻辑（本地 anisette + 配对文件）
                        isSignedIn.toggle()
                        accountName = isSignedIn ? "已登录的账号" : "未登录"
                        logText = isSignedIn ? "登录成功（示例）" : "已退出（示例）"
                    }) {
                        Text(loginButtonTitle)
                    }
                }

                Section(header: Text("内置网络"),
                        footer: Text("开启后不需要再装外部 VPN 应用。只影响本机内部通信，不代理上网流量。"))
                {
                    Toggle("内置回环 VPN", isOn: $tunnelOn)
                        .onChange(of: tunnelOn)
                        { newValue in
                            // TODO: 换成 NETunnelProviderManager 的 start / stop
                            logText = newValue ? "正在连接内置隧道…" : "已断开内置隧道"
                        }

                    HStack
                    {
                        Text("隧道地址")
                        Spacer()
                        Text("10.7.0.1").foregroundColor(.secondary).monospaced()
                    }
                }

                Section(header: Text("配对文件"),
                        footer: Text("配对文件只对当前这台手机有效，换手机或升级系统后要重新生成。"))
                {
                    HStack
                    {
                        Text("状态")
                        Spacer()
                        Text(pairingReady ? "已就绪" : "缺失")
                            .foregroundColor(pairingReady ? .green : .orange)
                    }

                    Button(action: {
                        // TODO: 打开文件选择器，把文件拷进固定目录
                        pairingReady = true
                        logText = "配对文件已导入（示例）"
                    }) {
                        Text("导入配对文件")
                    }

                    Button(action: {
                        // TODO: 读固定目录里的文件并校验
                        logText = pairingReady ? "校验通过（示例）" : "没找到文件（示例）"
                    }) {
                        Text("重新检查")
                    }
                }

                Section(header: Text("诊断"))
                {
                    Text(logText)
                        .font(.footnote)
                        .foregroundColor(.secondary)

                    Button(action: {
                        UIPasteboard.general.string = logText
                    }) {
                        Text("复制日志")
                    }
                }
            }
            .navigationTitle("新功能")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(.stack)
    }
}
