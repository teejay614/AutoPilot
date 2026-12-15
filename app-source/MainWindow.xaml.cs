using System.Collections.ObjectModel;
using System.Net;
using System.Net.Sockets;
using System.Text;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Controls.Primitives;
using System.Windows.Threading;

namespace AutoPilotPanel;

public partial class MainWindow : Window
{
    private const int Port = 2626; // same as "port" in the addon's data/settings.xml
    private readonly ObservableCollection<Character> characters = [];
    private UdpClient? udp;

    public MainWindow()
    {
        InitializeComponent();
        Characters.ItemsSource = characters;
        for (int tp = 1000; tp <= 3000; tp += 250)
        {
            WsTp.Items.Add(tp.ToString());
            ChainTp.Items.Add(tp.ToString());
        }
        try
        {
            udp = new UdpClient(new IPEndPoint(IPAddress.Loopback, Port)); // this PC only
            _ = Listen(udp);
        }
        catch (SocketException)
        {
            Waiting.Text = "Another AutoPilot window is already open. Close it, then start this one again.";
        }
        var timer = new DispatcherTimer { Interval = TimeSpan.FromSeconds(1) };
        timer.Tick += (_, _) => { foreach (var c in characters) if (!c.Connected) c.Refresh(); };
        timer.Start();
        Closed += (_, _) => udp?.Dispose();
    }

    private async Task Listen(UdpClient client)
    {
        while (true)
        {
            UdpReceiveResult packet;
            try { packet = await client.ReceiveAsync(); }
            catch (ObjectDisposedException) { return; }
            catch (SocketException) { continue; } // the game closed; keep listening
            try { Receive(packet); }
            catch (IndexOutOfRangeException) { } // a damaged message; the next one follows shortly
        }
    }

    private void Receive(UdpReceiveResult packet)
    {
        var lines = Encoding.UTF8.GetString(packet.Buffer).Split('\n');
        if (lines.Length < 2 || lines[0] != "AUTOPILOT1") return;
        var name = lines[1].Split('\t')[1];
        var character = characters.FirstOrDefault(c => c.Name == name);
        bool isNew = character is null;
        character ??= new Character { Name = name };
        character.Address = packet.RemoteEndPoint;
        character.LastSeen = DateTime.UtcNow;
        character.Read(lines);
        if (isNew) characters.Add(character);
        if (Characters.SelectedItem is null) Characters.SelectedItem = character;
        if (Characters.SelectedItem == character) ShowChoices(character);
    }

    private Character? Current => Characters.SelectedItem as Character;

    private void Characters_SelectionChanged(object sender, SelectionChangedEventArgs e)
    {
        Main.DataContext = Current;
        Main.Visibility = Current is null ? Visibility.Collapsed : Visibility.Visible;
        Waiting.Visibility = Current is null ? Visibility.Visible : Visibility.Collapsed;
        if (Current is { } c) ShowChoices(c);
    }

    private void ShowChoices(Character c)
    {
        foreach (ToggleButton b in ChainModes.Children) b.IsChecked = (string)b.Tag == c.ChainMode;
        Choose(WsTp, null, c.WsTp);
        Choose(ChainTp, null, c.ChainTp);
        Choose(Offense, c.OffenseModes, c.Gear);
        Choose(WeaponMode, c.WeaponModes, c.GearWeapon);
        GearModes.Visibility = c.GearLinked ? Visibility.Visible : Visibility.Collapsed;
        GearNote.Visibility = c.GearLinked ? Visibility.Collapsed : Visibility.Visible;
        NoAbilities.Visibility = c.Abilities.Count == 0 ? Visibility.Visible : Visibility.Collapsed;
    }

    private static void Choose(ComboBox box, string[]? options, string value)
    {
        if (box.IsDropDownOpen) return; // don't change it while the user is picking
        if (options is not null && !ReferenceEquals(box.ItemsSource, options)) box.ItemsSource = options;
        if (options is null && !box.Items.Contains(value)) box.Items.Add(value);
        box.SelectedItem = value;
    }

    // The addon does the work. Its next update, a moment later, shows what really changed.
    private void Send(string command)
    {
        if (Current?.Address is not { } address || udp is null) return;
        var bytes = Encoding.UTF8.GetBytes("cmd\t" + command);
        try { udp.Send(bytes, bytes.Length, address); }
        catch (SocketException) { }
    }

    private static string OnOff(bool on) => on ? "on" : "off";
    private static Row RowOf(object sender) => (Row)((FrameworkElement)sender).DataContext;

    private void Auto_Click(object sender, RoutedEventArgs e) { if (Current is { } c) Send(OnOff(!c.On)); }
    private void Ws_Click(object sender, RoutedEventArgs e) { if (Current is { } c) Send("ws " + OnOff(!c.WsOn)); }
    private void Chase_Click(object sender, RoutedEventArgs e) { if (Current is { } c) Send("chase " + OnOff(!c.Chase)); }
    private void LowHp_Click(object sender, RoutedEventArgs e) { if (Current is { } c) Send("lowhp " + OnOff(!c.LowHp)); }
    private void Chain_Click(object sender, RoutedEventArgs e) => Send("sc " + ((ToggleButton)sender).Tag);
    private void Ability_Click(object sender, RoutedEventArgs e) => Send($"ja {RowOf(sender).Name} {OnOff(!RowOf(sender).On)}");
    private void Skill_Click(object sender, RoutedEventArgs e) => Send($"ws use {RowOf(sender).Name} {OnOff(!RowOf(sender).On)}");
    private void First_Click(object sender, RoutedEventArgs e) => Send("ws first " + RowOf(sender).Name);
    private void ClearFirst_Click(object sender, RoutedEventArgs e) => Send("ws first none");
    private void KeepOnTop_Click(object sender, RoutedEventArgs e) => Topmost = ((CheckBox)sender).IsChecked == true;

    private void WsTp_Closed(object? sender, EventArgs e) { if (Current is { } c && WsTp.SelectedItem is string v && v != c.WsTp) Send("ws tp " + v); }
    private void ChainTp_Closed(object? sender, EventArgs e) { if (Current is { } c && ChainTp.SelectedItem is string v && v != c.ChainTp) Send("sc tp " + v); }
    private void Offense_Closed(object? sender, EventArgs e) { if (Current is { } c && Offense.SelectedItem is string v && v != c.Gear) Send("gear " + v); }
    private void WeaponMode_Closed(object? sender, EventArgs e) { if (Current is { } c && WeaponMode.SelectedItem is string v && v != c.GearWeapon) Send("weapon " + v); }
}
