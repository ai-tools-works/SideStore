//
//  NewFeaturesView.swift
//  AltStore
//
//  「新功能」页：全部读真实数据，按钮跳到真实功能页，不做假动作。
//

import SwiftUI

struct NewFeaturesView: View
{
    var onOpenSettings: () -> Void = {}

    @State private var isSignedIn: Bool = false
    @State private var accountEmail: String = ""
    @State private var teamCount: Int = 0

    @State private var pairingReady: Bool = false
    @State private var pairingFileName: String = ""
    @State private var pairingSize: String = ""

    @State private var anisetteServer: String = ""

    var body: some View
    {
        NavigationView
        {
            List
            {
                Section(header: Text("账号（真实状态）"))
                {
                    HStack
                    {
                        Text("状态")
                        Spacer()
                        Text(isSignedIn ? "已登录" : "未登录")
                            .foregroundColor(isSignedIn ? .green : .orange)
                    }

                    if isSignedIn
                    {
                        HStack
                        {
                            Text("Apple ID")
                            Spacer()
                            Text(accountEmail).foregroundColor(.secondary)
                        }

                        HStack
                        {
                            Text("团队")
                            Spacer()
                            Text("\(teamCount) 个").foregroundColor(.secondary)
                        }
                    }

                    SwiftUI.Button("打开账号设置") {
                        onOpenSettings()
                    }
                }

                Section(header: Text("配对文件（真实状态）"),
                        footer: Text(pairingReady ? "iOS 26.x 需要 RPPairing 生成的配对文件，旧的 lockdown 文件会报 BrokenPipe(32) / -22410。" : "没检测到配对文件，点下面的「管理和导入」从「文件」里选一个。"))
                {
                    HStack
                    {
                        Text("状态")
                        Spacer()
                        Text(pairingReady ? "已就绪" : "缺失")
                            .foregroundColor(pairingReady ? .green : .orange)
                    }

                    if pairingReady
                    {
                        HStack
                        {
                            Text("文件")
                            Spacer()
                            Text(pairingFileName).foregroundColor(.secondary)
                        }

                        HStack
                        {
                            Text("大小")
                            Spacer()
                            Text(pairingSize).foregroundColor(.secondary)
                        }
                    }

                    NavigationLink(destination: PairingFileManagementView()) {
                        Text("管理和导入配对文件")
                    }
                }

                Section(header: Text("anisette（真实状态）"),
                        footer: Text("这是 SideStore 当前实际使用的 anisette 服务器，要改去「设置 → 高级 → Anisette Servers」。"))
                {
                    HStack
                    {
                        Text("服务器")
                        Spacer()
                        Text(anisetteServer).foregroundColor(.secondary).lineLimit(1)
                    }
                }
            }
            .navigationTitle("新功能")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                self.refresh()
            }
        }
        .navigationViewStyle(.stack)
    }

    private func refresh()
    {
        let context = DatabaseManager.shared.viewContext
        if let account = DatabaseManager.shared.activeAccount(in: context)
        {
            isSignedIn = true
            accountEmail = account.appleID
            teamCount = account.teams.count
        }
        else
        {
            isSignedIn = false
            accountEmail = ""
            teamCount = 0
        }

        let manager = PairingFileManager.shared
        pairingReady = manager.hasPairingFile()

        let proto = manager.activeProtocol
        let meta = manager.metadata(for: proto)
        pairingFileName = manager.pairingFileURL(for: proto).lastPathComponent
        pairingSize = meta.exists ? ByteCountFormatter.string(fromByteCount: meta.size, countStyle: .file) : ""

        anisetteServer = UserDefaults.standard.menuAnisetteURL
    }
}
