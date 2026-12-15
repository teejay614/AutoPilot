using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Net;

namespace AutoPilotPanel;

public class Observable : INotifyPropertyChanged
{
    public event PropertyChangedEventHandler? PropertyChanged;
    protected void Raise(string? name) => PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(name));
}

/// <summary>One row of a list: an ability, a weaponskill, a chain step or a log line.</summary>
public class Row : Observable
{
    public string Name { get; private set; } = "";
    public string Detail { get; private set; } = "";
    public string Extra { get; private set; } = "";
    public bool On { get; private set; }

    public void Set(string name, string detail, string extra = "", bool on = false)
    {
        // Always refresh, so a box you ticked goes back if the addon didn't accept the change.
        (Name, Detail, Extra, On) = (name, detail, extra, on);
        Raise(null);
    }
}

/// <summary>Everything the addon last told us about one character.</summary>
public class Character : Observable
{
    public string Name { get; init; } = "";
    public IPEndPoint? Address { get; set; }
    public DateTime LastSeen { get; set; }

    public bool Connected => (DateTime.UtcNow - LastSeen).TotalSeconds < 3;
    public bool On { get; private set; }
    public bool WsOn { get; private set; }
    public bool Chase { get; private set; }
    public bool LowHp { get; private set; }
    public bool GearLinked { get; private set; }
    public string Job { get; private set; } = "";
    public string Tp { get; private set; } = "0";
    public string Hp { get; private set; } = "0";
    public string Target { get; private set; } = "";
    public string Doing { get; private set; } = "";
    public string Weapon { get; private set; } = "";
    public string Gear { get; private set; } = "";
    public string GearWeapon { get; private set; } = "";
    public string WsTp { get; private set; } = "1000";
    public string ChainMode { get; private set; } = "auto";
    public string ChainTp { get; private set; } = "2000";
    public string Window { get; private set; } = "";
    public string LowHpText { get; private set; } = "";
    public string[] OffenseModes { get; private set; } = [];
    public string[] WeaponModes { get; private set; } = [];

    public string Title => Connected ? $"{Name}  {Job}" : $"{Name}  (no signal)";
    public string MainButton => On ? "Auto is ON" : "Auto is OFF";
    public string GearText => GearLinked ? "" : "GearSwap isn't linked for this job. Gear still swaps, but modes can't be shown here.";

    public ObservableCollection<Row> Steps { get; } = [];
    public ObservableCollection<Row> Abilities { get; } = [];
    public ObservableCollection<Row> Skills { get; } = [];
    public ObservableCollection<Row> Log { get; } = [];

    public void Read(string[] lines)
    {
        List<string[]> steps = [], abilities = [], skills = [], log = [];
        foreach (var line in lines.Skip(1))
        {
            var f = line.Split('\t');
            string F(int i) => i < f.Length ? f[i] : "";
            switch (f[0])
            {
                case "char": Job = F(2); break;
                case "state":
                    On = F(1) == "1"; Tp = F(2); Hp = F(3);
                    Target = F(5) == "" ? "No target" : $"{F(5)}  {F(6)}%{(F(4) == "1" ? "" : "  (not engaged)")}";
                    Doing = F(7);
                    break;
                case "gear": Weapon = F(1); Gear = F(2); GearWeapon = F(3); GearLinked = F(4) == "1"; break;
                case "ws": WsOn = F(1) == "1"; WsTp = F(2); break;
                case "chain": ChainMode = F(1); ChainTp = F(2); Window = F(3); break;
                case "opts": Chase = F(1) == "1"; LowHp = F(2) == "1"; LowHpText = $"Switch to safer gear below {F(3)}% HP"; break;
                case "modes":
                    var list = F(2).Split(',', StringSplitOptions.RemoveEmptyEntries);
                    if (F(1) == "weapon") { if (!WeaponModes.SequenceEqual(list)) WeaponModes = list; }
                    else if (!OffenseModes.SequenceEqual(list)) OffenseModes = list;
                    break;
                case "step": steps.Add(f); break;
                case "ja": abilities.Add(f); break;
                case "skill": skills.Add(f); break;
                case "log": log.Insert(0, f); break;
            }
        }
        Sync(Steps, steps, (r, f, i) => r.Set($"{i + 1}. {f[1]}", f[2] + (f[3] == "" ? "" : "  by " + f[3]), f[4]));
        Sync(Abilities, abilities, (r, f, _) => r.Set(f[1], f[3], "", f[2] == "1"));
        Sync(Skills, skills, (r, f, _) => r.Set(f[1], f[3], "", f[2] == "1"));
        Sync(Log, log, (r, f, _) => r.Set(f[3], f[2]));
        Raise(null);
    }

    public void Refresh() => Raise(null);

    // Reuse rows so the lists don't flicker or lose keyboard focus on each update.
    private static void Sync(ObservableCollection<Row> rows, List<string[]> data, Action<Row, string[], int> set)
    {
        while (rows.Count > data.Count) rows.RemoveAt(rows.Count - 1);
        while (rows.Count < data.Count) rows.Add(new Row());
        for (int i = 0; i < data.Count; i++) set(rows[i], data[i], i);
    }
}
